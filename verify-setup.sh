#!/bin/zsh

echo "🔍 Verificando configuración..."

# Verificar archivos clave
files=(
    "src/app/models/todo.model.ts"
    "src/app/services/todo.service.ts"
    "src/app/home/home.page.ts"
    "src/app/components/create-list-modal/create-list-modal.component.ts"
    "src/app/components/task-detail-modal/task-detail-modal.component.ts"
    "src/app/app.routes.ts"
    "src/main.ts"
)

for file in $files; do
    if [[ -f "$file" ]]; then
        echo "✅ $file"
    else
        echo "❌ $file"
    fi
done

echo ""
echo "🚀 Para ejecutar la app:"
echo "ionic serve"
