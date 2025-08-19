# DocuSense Docker Setup

This document provides instructions for building and running the DocuSense application using Docker.

## Building the Docker Image

Use the following command to build the Docker image for the linux/amd64 platform:

```bash
docker build --platform linux/amd64 -t yourimageidentifier .
```

## Running the Docker Container

Use the following command to run the application:

```bash
docker run -v /path/to/credentials:/credentials \
  -e ADOBE_EMBED_API_KEY=<ADOBE_EMBED_API_KEY> \
  -e LLM_PROVIDER=gemini \
  -e GOOGLE_APPLICATION_CREDENTIALS=/credentials/adbe-gcp.json \
  -e GEMINI_MODEL=gemini-2.5-flash \
  -e TTS_PROVIDER=azure \
  -e AZURE_TTS_KEY=TTS_KEY \
  -e AZURE_TTS_ENDPOINT=TTS_ENDPOINT \
  -p 8080:8080 \
  yourimageidentifier
```

## Environment Variables

The application requires the following environment variables:

- `ADOBE_EMBED_API_KEY`: API key for Adobe PDF Embed API
- `LLM_PROVIDER`: Set to "gemini" for Google Gemini
- `GOOGLE_APPLICATION_CREDENTIALS`: Path to the GCP service account JSON file
- `GEMINI_MODEL`: Set to "gemini-2.5-flash"
- `TTS_PROVIDER`: Set to "azure" for Azure Text-to-Speech
- `AZURE_TTS_KEY`: Azure Text-to-Speech API key
- `AZURE_TTS_ENDPOINT`: Azure Text-to-Speech endpoint URL

## Accessing the Application

Once running, the application will be accessible at:
- **Frontend**: http://localhost:8080
- **API Documentation**: http://localhost:8080/docs
- **Health Check**: http://localhost:8080/health

## Docker Image Architecture

The Docker image uses a multi-stage build process:

1. **Frontend Build Stage**: Builds the React application using Node.js
2. **Production Stage**: Sets up Python environment, installs backend dependencies, and serves both the API and static frontend files

## File Structure in Container

```
/app/
├── backend/                 # Python FastAPI backend
│   ├── app/                # FastAPI application modules
│   ├── requirements.txt    # Python dependencies
│   ├── start.py           # Application entry point
│   ├── uploads/           # Document upload directory
│   └── audio_cache/       # TTS audio cache directory
└── frontend/
    └── dist/              # Built React application
```

## Health Check

The container includes a health check that verifies the application is running properly:
- **Endpoint**: `/health`
- **Interval**: 30 seconds
- **Timeout**: 10 seconds
- **Retries**: 3

## Troubleshooting

### Container won't start
- Check that all required environment variables are provided
- Verify the credentials volume mount path exists
- Check container logs: `docker logs <container_id>`

### Application not accessible
- Ensure port 8080 is properly mapped: `-p 8080:8080`
- Check if another service is using port 8080
- Verify firewall settings allow traffic on port 8080

### API errors
- Check the health endpoint: http://localhost:8080/health
- Verify environment variables are set correctly
- Check that the GCP credentials file is properly mounted and accessible