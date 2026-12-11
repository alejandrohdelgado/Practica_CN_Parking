from flask import Flask, request

app = Flask(__name__)

@app.get("/quote")
def quote():
    hours = request.args.get("hours", type=int)
    if hours is None or hours < 1:
        return {"error": "El tiempo ha de ser un numero entero"}
    price = hours * 200
    return {"price": price}