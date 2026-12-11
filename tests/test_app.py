import unittest

from src.app import app

class QuoteTest(unittest.TestCase):
    def test_hourly_rate(self):
        response = app.test_client().get('/quote?hours=2')
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, {'price': 400})