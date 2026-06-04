#!/bin/bash

# Este script simula o build para o Vercel
# Como não temos Rust no ambiente do Vercel por padrão, 
# assumimos que o usuário quer rodar a parte web.

echo "Iniciando build para Vercel..."

# Instalar dependências
npm install

# Rodar o build do Vite
# Nota: O projeto original usa 'cargo xtask web build', 
# mas aqui usaremos o comando npm direto para compatibilidade.
npm run build

echo "Build finalizado com sucesso!"
