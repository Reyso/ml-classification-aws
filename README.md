# Classificação com Machine Learning e implantação na AWS

Projeto de estudo que combina treinamento e avaliação de um classificador com sua disponibilização em uma aplicação web na AWS.

## Objetivo

Praticar o ciclo de treinamento, avaliação, serialização e implantação de um modelo de classificação, conectando conhecimentos de Ciência de Dados e infraestrutura em nuvem.

## Modelagem

- Dataset Iris disponibilizado pelo Scikit-learn, com seleção das classes Setosa e Versicolor.
- Divisão estratificada em treino e teste, reservando 20% para teste.
- Classificador Random Forest com ajuste de hiperparâmetros via RandomizedSearchCV.
- Busca com 30 combinações e validação cruzada de cinco partições, orientada por F1-score.
- Avaliação no conjunto de teste com acurácia, F1-score e relatório de classificação.
- Serialização do melhor estimador com Joblib.

Na execução local de validação, o modelo obteve acurácia de **1,00** e F1-score de **1,00** em **20 amostras de teste** (10 por classe), após treinamento com 80 amostras. Os resultados completos estão em [results/metrics.json](results/metrics.json). O dataset é didático, pequeno e restrito a duas espécies; esses resultados não demonstram desempenho em problemas reais nem em outras classes. A probabilidade exibida é a estimativa do classificador e não foi calibrada.

## Arquitetura

```mermaid
flowchart LR
    A[Iris / Scikit-learn] --> B[Treinamento e avaliação local]
    B --> C[Modelo serializado com Joblib]
    C --> D[Amazon S3]
    E[Código Flask e interface HTML] --> D
    D --> F[Amazon EC2 / Gunicorn / Flask]
    G[Usuário / formulário web] --> F
    F --> H[Classe prevista e probabilidade estimada]
    I[Terraform] -. provisiona .-> D
    I -. provisiona .-> F
    J[IAM] -. autoriza leitura do S3 .-> F
```

## Tecnologias

Python, Scikit-learn, Joblib, Flask, Gunicorn, Terraform, Amazon EC2, Amazon S3 e AWS IAM.

O Dockerfile do laboratório prepara um ambiente de ferramentas para Terraform e AWS CLI. A implantação em EC2 consultada executa Python/Gunicorn diretamente na instância.

## O que o código demonstra

- Preparação de um experimento reproduzível com semente fixa.
- Seleção de hiperparâmetros com validação cruzada.
- Avaliação de um modelo em dados separados do treinamento.
- Aplicação Flask com rota POST `/predict`, recebendo dados de um formulário e renderizando HTML.
- Provisionamento de EC2, S3, permissões IAM e grupo de segurança com Terraform.
- Inicialização da aplicação na instância e recuperação dos arquivos armazenados no S3.

## Limites e próximos passos

O projeto é um laboratório educacional. A configuração com múltiplas instâncias não comprova alta disponibilidade, pois o código consultado não inclui balanceamento entre essas instâncias. A versão organizada valida as entradas, registra as dependências e restringe o acesso da aplicação a um CIDR configurado. HTTPS, autenticação, monitoramento do modelo e automação do ciclo de vida são possíveis evoluções.

## Autoria e contexto

Reyso Teixeira.

## Executar localmente

Requisitos: Python 3.11 ou 3.12 e Git. Execute na raiz do repositório:

```bash
python -m venv .venv
# Windows PowerShell:
.venv/Scripts/Activate.ps1
# Linux/macOS: source .venv/bin/activate
python -m pip install -r requirements.txt
python ml_app/cria_modelo.py
python ml_app/app.py
```

Abra `http://127.0.0.1:5000`. Exemplo de entrada: 5.1, 3.5, 1.4 e 0.2. O modelo é gerado localmente e não é versionado; execute o treinamento antes de iniciar a aplicação. O comando de treinamento atualiza também o JSON de métricas.

## Implantar em EC2

Requisitos adicionais: Terraform, AWS CLI autenticado e Bash (Linux, macOS ou WSL). O provisionamento cria recursos cobrados pela AWS. Não é necessário publicar chaves ou credenciais no repositório.

1. Treine o modelo localmente antes da implantação.
2. Copie `iac_deploy/terraform.tfvars.example` para `iac_deploy/terraform.tfvars`.
3. Informe um bucket globalmente único, uma AMI Amazon Linux compatível com Python 3.11/3.12 na região escolhida e seu IP público com sufixo `/32` em `allowed_cidr`.
4. Execute:

```bash
cd iac_deploy
terraform init
terraform validate
terraform plan
terraform apply
```

Acesse `http://IP_PUBLICO:5000` usando o IP de saída e a rede autorizada. Aguarde a inicialização da instância. A versão de Python da AMI precisa ser compatível com as dependências; o script de inicialização usa `yum` e `python3` da imagem escolhida.

O upload para S3 ocorre durante a criação do bucket pelo provisioner. Para atualizar a aplicação em recursos existentes, envie novamente os arquivos com `bash upload_to_s3.sh NOME_DO_BUCKET` e recrie as instâncias de laboratório para que o bootstrap seja executado novamente.

Para remover os recursos criados pelo laboratório:

```bash
terraform plan -destroy
terraform destroy
```

A remoção esvazia o bucket dedicado ao projeto. Utilize somente um bucket exclusivo para este laboratório.

## Verificação realizada

Treinamento local executado e aplicação verificada com cliente de teste Flask: página inicial, classificação de exemplo e rejeição de campos ausentes e valores não finitos. A infraestrutura foi revisada estaticamente; não foi realizada uma nova implantação AWS nesta organização do repositório.
