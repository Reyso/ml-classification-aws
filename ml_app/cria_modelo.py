
import numpy as np
import pandas as pd
import joblib
from pathlib import Path
import json

from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split, RandomizedSearchCV
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, f1_score, classification_report

seed = 42

# Carregando dataset
iris = load_iris(as_frame=True)

X = iris.data
y = iris.target

# Selecionando apenas duas classes
mask = y < 2

X = X[mask]
y = y[mask]

# Treino e teste
Xtrain, Xtest, ytrain, ytest = train_test_split(
    X,
    y,
    test_size=0.2,
    random_state=seed,
    stratify=y
)

# Hiperparâmetros
param_dist = {
    'n_estimators': [50, 100, 200, 300],
    'max_depth': [None, 3, 5, 10, 15],
    'min_samples_split': [2, 5, 10],
    'min_samples_leaf': [1, 2, 4],
    'max_features': ['sqrt', 'log2', None],
    'criterion': ['gini', 'entropy', 'log_loss']
}

# Modelo
rf_model = RandomForestClassifier(random_state=seed)

# Otimização
randomized_search = RandomizedSearchCV(
    rf_model,
    param_distributions=param_dist,
    n_iter=30,
    cv=5,
    scoring='f1',
    n_jobs=-1,
    random_state=seed
)

search = randomized_search.fit(Xtrain, ytrain)

# Melhor modelo
best_model = search.best_estimator_

# Predições
ypred = best_model.predict(Xtest)

# Métricas
model_accuracy = accuracy_score(ytest, ypred)
model_f1 = f1_score(ytest, ypred)

print("=" * 40)
print("Melhores parâmetros:", search.best_params_)
print("Accuracy:", model_accuracy)
print("F1-score:", model_f1)
print("\nRelatório de classificação:")
print(classification_report(
    ytest,
    ypred,
    target_names=['Setosa', 'Versicolor']
))
print("=" * 40)

# Salvando modelo
joblib.dump(best_model, Path(__file__).with_name('random_forest.pkl'))

results_dir = Path(__file__).resolve().parents[1] / 'results'
results_dir.mkdir(exist_ok=True)
(results_dir / 'metrics.json').write_text(json.dumps({
    'dataset': 'Iris (Setosa e Versicolor)',
    'random_state': seed,
    'train_samples': len(ytrain),
    'test_samples': len(ytest),
    'accuracy': model_accuracy,
    'f1_score': model_f1,
    'best_params': search.best_params_,
    'classification_report': classification_report(ytest, ypred, output_dict=True)
}, indent=2), encoding='utf-8')

print("Modelo salvo com sucesso!")
