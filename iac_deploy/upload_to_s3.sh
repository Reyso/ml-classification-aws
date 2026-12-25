
#!/bin/bash

set -e

BUCKET_NAME="$1"

if [ -z "$BUCKET_NAME" ]; then
    echo "Erro: nome do bucket não informado."
    exit 1
fi

echo "Enviando aplicação para o bucket: $BUCKET_NAME"

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
aws s3 cp "$SCRIPT_DIR/../ml_app" "s3://${BUCKET_NAME}/" --recursive --exclude "__pycache__/*"
aws s3 cp "$SCRIPT_DIR/../requirements.txt" "s3://${BUCKET_NAME}/requirements.txt"

echo "Upload concluído!"
