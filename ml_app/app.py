
from flask import Flask, request, render_template
import joblib
from pathlib import Path
import math
import pandas as pd

app = Flask(__name__)

# Carregando modelo
modelo_final = joblib.load(Path(__file__).with_name("random_forest.pkl"))

# Classes
classes = {
    0: "Iris Setosa",
    1: "Iris Versicolor"
}


@app.route('/')
def home():
    return render_template('index.html')


@app.route('/predict', methods=['POST'])
def predict():

    try:
        features = [float(request.form[f'feature{i}']) for i in range(1, 5)]
        if not all(math.isfinite(value) and value > 0 for value in features):
            raise ValueError("Medidas devem ser positivas e finitas")
    except (KeyError, ValueError):
        return render_template('index.html', prediction_text='Informe quatro medidas positivas e válidas.'), 400

    final_features = pd.DataFrame([features], columns=modelo_final.feature_names_in_)

    prediction = modelo_final.predict(final_features)
    probabilities = modelo_final.predict_proba(final_features)

    resultado = int(prediction[0])
    probabilidade = probabilities[0][list(modelo_final.classes_).index(resultado)]

    print("=" * 40)
    print("Features:", features)
    print("Predição:", resultado)
    print("Probabilidades:", probabilities)
    print("=" * 40)

    prediction_text = (
        f"Espécie prevista: {classes[resultado]} | "
        f"Probabilidade estimada: {probabilidade:.2%}"
    )

    return render_template(
        'index.html',
        prediction_text=prediction_text
    )


if __name__ == '__main__':
    app.run()
