from quiz_core import Question, Quiz

def build_quiz():
    questions = [
        Question(
            "What is the capital of France?",
            ["London", "Berlin", "Paris", "Madrid"],
            2
        ),
        Question(
            "Which language is this program written in?",
            ["Java", "Python", "C++", "Go"],
            1
        ),
    ]
    return Quiz(questions)


def run_console_quiz():
    quiz = build_quiz()

    print("\n==== Welcome to the Python Quiz ====\n")

    while quiz.has_next():
        q = quiz.get_next()
        print(q.prompt)

        for i, opt in enumerate(q.options):
            print(f"{i+1}. {opt}")

        try:
            user_answer = int(input("Your answer: ")) - 1
        except ValueError:
            print("Invalid input. Counting as wrong.")
            user_answer = -1

        correct = q.check_answer(user_answer)
        quiz.update_score(correct)

        print("Correct!\n" if correct else "Wrong!\n")

    print(f"Quiz Complete! Your score: {quiz.score}/{len(quiz.questions)}")


if __name__ == "__main__":
    run_console_quiz()