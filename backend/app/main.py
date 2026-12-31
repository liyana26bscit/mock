from fastapi import FastAPI

app = FastAPI(title="RESOLVEA API", version="0.1.0")


@app.get("/health", tags=["health"])
def health_check() -> dict[str, str]:
    return {"status": "ok", "service": "resolvea-api"}
