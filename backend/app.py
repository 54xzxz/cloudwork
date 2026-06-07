from flask import Flask, jsonify
import redis
import os

app = Flask(__name__)

redis_client = redis.Redis(
    host=os.getenv("REDIS_HOST", "redis"),
    port=int(os.getenv("REDIS_PORT", 6379)),
    decode_responses=True
)

@app.route("/")
def hello():
    print("后端收到请求", flush=True)

    redis_client.incr("visit_count")
    count = redis_client.get("visit_count")

    return jsonify({
        "message": "Hello Flask",
        "visit_count": count
    })

@app.route("/api/ping")
def ping():
    print("后端收到前端请求：/api/ping", flush=True)

    return jsonify({
        "status": "ok",
        "msg": "frontend -> backend communication success"
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)