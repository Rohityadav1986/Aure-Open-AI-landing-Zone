import os
import uuid
from datetime import datetime, timezone

from azure.cosmos import CosmosClient, PartitionKey
from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from openai import AzureOpenAI
from opentelemetry import trace
from pydantic import BaseModel

if os.getenv("APPLICATIONINSIGHTS_CONNECTION_STRING"):
    from azure.monitor.opentelemetry import configure_azure_monitor

    configure_azure_monitor()

credential = DefaultAzureCredential()
token_provider = get_bearer_token_provider(
    credential, "https://cognitiveservices.azure.com/.default"
)
openai = AzureOpenAI(
    azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
    api_version=os.getenv("AZURE_OPENAI_API_VERSION", "2024-10-21"),
    azure_ad_token_provider=token_provider,
)
cosmos = CosmosClient(os.environ["COSMOS_ENDPOINT"], credential=credential)
database = cosmos.create_database_if_not_exists(os.getenv("COSMOS_DATABASE", "genai"))
conversations = database.create_container_if_not_exists(
    id=os.getenv("COSMOS_CONTAINER", "conversations"),
    partition_key=PartitionKey(path="/id"),
)

app = FastAPI(title="Azure GenAI RAG API")


class ChatRequest(BaseModel):
    message: str
    conversation_id: str | None = None


class ChatResponse(BaseModel):
    answer: str
    conversation_id: str
    sources: list[str]


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/", include_in_schema=False)
def home() -> FileResponse:
    return FileResponse("index.html")


@app.post("/chat", response_model=ChatResponse)
def chat(request: ChatRequest) -> ChatResponse:
    if not request.message.strip():
        raise HTTPException(status_code=400, detail="message is required")

    conversation_id = request.conversation_id or str(uuid.uuid4())
    response = openai.chat.completions.create(
        model=os.environ["AZURE_OPENAI_CHAT_DEPLOYMENT"],
        messages=[
            {"role": "system", "content": "You are a precise enterprise knowledge assistant."},
            {"role": "user", "content": request.message},
        ],
        temperature=0,
    )
    usage = response.usage
    span = trace.get_current_span()
    if usage:
        span.set_attribute("genai.prompt_tokens", usage.prompt_tokens)
        span.set_attribute("genai.completion_tokens", usage.completion_tokens)
        span.set_attribute("genai.total_tokens", usage.total_tokens)
    answer = response.choices[0].message.content or "No answer was returned."
    conversations.upsert_item(
        {
            "id": conversation_id,
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "user_message": request.message,
            "assistant_message": answer,
        }
    )
    return ChatResponse(answer=answer, conversation_id=conversation_id, sources=[])
