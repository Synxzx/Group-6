class Question:
    def __init__(self, question_text, options, correct_index):
        self.question_text = question_text
        self.options = options
        self.correct_index = correct_index

class Quiz:
    def __init__(self, filename):
        self.questions = []
        self.score = 0
        self.load_questions(filename)

def load_questions(self, filename):
        with open(filename, 'r') as file:
            for line in file:
                line = line.strip()
                if line:
                    parts = line.split('|')
                    question_text = parts[0]
                    options = parts[1].split(',')
                    correct_index = int(parts[2])
                    question = Question(question_text, options, correct_index)
                    self.questions.append(question)
def run_quiz(self):
        for i, question in enumerate(self.questions):
            print(f"Question {i+1}: {question.question_text}")
            for j, option in enumerate(question.options):
                print(f"{j+1}. {option}")
            try:
                user_answer = int(input("Your answer (number): ")) - 1
                if user_answer < 0 or user_answer >= 4:
                    print("Answer out of range. Skipping question.")
                    continue
                if user_answer == question.correct_index:
                    print("Correct!")
                    self.score += 1
                else:
                    print(f"Wrong! Correct answer is {question.options[question.correct_index]}")
            except ValueError:
<<<<<<< HEAD
                print("Invalid input. Skipping question.")
=======
<<<<<<< Updated upstream
                print("Invalid input. Skipping question.")
=======
>>>>>>> e0a086a723538f4755654cf846a08f23a533ca54

        print()

        print(f"Your final score: {self.score}/{len(self.questions)}")


        if __name__ == "_main_":

            quiz = Quiz("questions.txt")

            quiz.run_quiz()
           
