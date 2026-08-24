import os
import sys
import uuid
from pathlib import Path

from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from azure.search.documents import SearchClient
from azure.storage.blob import BlobServiceClient
from openai import AzureOpenAI

if len(sys.argv) != 2:
    raise SystemExit("Usage: python ingest_documents.py <documents-folder>")

folder = Path(sys.argv[1])
credential = DefaultAzureCredential()
openai = AzureOpenAI(
    azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
    api_version=os.getenv("AZURE_OPENAI_API_VERSION", "2024-10-21"),
    azure_ad_token_provider=get_bearer_token_provider(
        credential, "https://cognitiveservices.azure.com/.default"
    ),
)
search = SearchClient(
    os.environ["AZURE_SEARCH_ENDPOINT"],
    os.getenv("AZURE_SEARCH_INDEX", "documents"),
    credential,
)
blob = BlobServiceClient(os.environ["AZURE_STORAGE_ACCOUNT_URL"], credential=credential)
container = blob.get_container_client(os.getenv("AZURE_STORAGE_CONTAINER", "documents"))
try:
    container.create_container()
except Exception:
    pass

records = []
for path in folder.rglob("*"):
    if not path.is_file() or path.suffix.lower() not in {".txt", ".md", ".pdf"}:
        continue
    if path.suffix.lower() == ".pdf":
        from pypdf import PdfReader

        content = "\n".join(page.extract_text() or "" for page in PdfReader(path).pages)
    else:
        content = path.read_text(encoding="utf-8")
    container.upload_blob(name=path.name, data=content, overwrite=True)
    chunks = [content[index:index + 1200] for index in range(0, len(content), 1000)]
    for chunk in chunks:
        embedding = openai.embeddings.create(
            model=os.environ["AZURE_OPENAI_EMBEDDING_DEPLOYMENT"], input=chunk
        ).data[0].embedding
        records.append({
            "id": str(uuid.uuid4()),
            "content": chunk,
            "source": path.name,
            "content_vector": embedding,
        })

if records:
    search.upload_documents(records)
print(f"Indexed {len(records)} document chunks")
