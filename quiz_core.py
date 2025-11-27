class Question:
    def __init__(self, prompt, options, answer):
        self.prompt = prompt
        self.options = options
        self.answer = answer

    def check_answer(self, user_answer):
        return user_answer == self.answer


class Quiz:
    def __init__(self, questions):
        self.questions = questions
        self.score = 0
        self.current = 0

    def has_next(self):
        return self.current < len(self.questions)

    def get_next(self):
        question = self.questions[self.current]
        self.current += 1
        return question

    def update_score(self, correct):
        if correct:
            self.score += 1
