# GenAI RAG application

This FastAPI service is a simple chatbot using Azure OpenAI and Cosmos DB for conversation history. It authenticates with the App Service user-assigned managed identity. Azure AI Search remains available in the platform for a future document-grounded version.

## Run locally

Set the variables in `.env.example` in your shell, then install dependencies and run:

```powershell
pip install -r requirements.txt
uvicorn app:app --reload
```

Chat with `POST /chat` using `{ "message": "...", "conversation_id": "optional-id" }`.
