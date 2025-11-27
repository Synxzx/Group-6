from flask import Flask, jsonify
from quiz_core import Question

app = Flask(__name__)

QUESTIONS = [
    Question(
        "What is the largest planet?",
        ["Earth", "Mars", "Jupiter", "Saturn"],
        2
    ),
    Question(
        "2 + 2 = ?",
        ["3", "4", "5", "22"],
        1
    ),
]


@app.get("/questions")
def get_questions():
    return jsonify([
        {
            "prompt": q.prompt,
            "options": q.options,
            "answer": q.answer
        }
        for q in QUESTIONS
    ])


if __name__ == "__main__":
    app.run(port=5000, debug=True)