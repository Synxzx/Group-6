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