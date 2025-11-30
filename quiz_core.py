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