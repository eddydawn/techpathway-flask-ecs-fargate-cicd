
from flask import Flask

app = Flask(__name__)


@app.route("/", methods=["GET"])
def home():
    return "Hello from CI/CD Pipeline!\n", 200, {
        "Content-Type": "text/plain; charset=utf-8"
    }


@app.route("/health", methods=["GET"])
def health():
    return {"status": "healthy"}, 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=3000, debug=False)
