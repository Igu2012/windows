# Aero - Deploy no Vercel

Este documento fornece um guia passo a passo para realizar o deploy do frontend web do projeto Aero na plataforma Vercel. O projeto Aero é uma arquitetura de emulação de sistema, e esta configuração foca especificamente na parte web, que pode ser executada diretamente no navegador.

## 1. Introdução

O projeto Aero utiliza Rust e WebAssembly (WASM) para a lógica de emulação e um frontend web construído com Vite, React e TypeScript. Para simplificar o deploy no Vercel, que é otimizado para aplicações frontend, adaptamos o processo de build para focar na parte web e garantir a compatibilidade com o ambiente do Vercel.

## 2. Pré-requisitos

Antes de iniciar, certifique-se de ter os seguintes itens:

*   **Git:** Para clonar o repositório.
*   **Node.js e npm:** Para gerenciar as dependências do projeto. Recomenda-se a versão especificada no `.nvmrc` do projeto (atualmente `^22.11.0 <23`).
*   **Conta Vercel:** Uma conta ativa no Vercel.
*   **Vercel CLI (Opcional):** Para deploy via linha de comando (`npm i -g vercel`).

## 3. Configuração Local (Opcional)

Para testar o projeto localmente ou inspecionar o código, siga estes passos:

1.  **Clone o repositório:**
    ```bash
    git clone https://github.com/wilsonzlin/aero.git
    cd aero
    ```

2.  **Instale as dependências:**
    ```bash
    npm install
    ```

3.  **Execute o projeto em modo de desenvolvimento:**
    ```bash
    npm run dev:web
    ```
    Isso iniciará o servidor de desenvolvimento do Vite para a aplicação web.

## 4. Preparação para o Deploy no Vercel

Para garantir que o Aero funcione corretamente no Vercel, algumas configurações são necessárias, principalmente relacionadas às políticas de segurança e ao processo de build do WebAssembly.

### 4.1. `vercel.json`

O arquivo `vercel.json` na raiz do projeto foi configurado para otimizar o deploy e garantir que as políticas de segurança necessárias para o WebAssembly e `SharedArrayBuffer` sejam aplicadas. As políticas `Cross-Origin-Opener-Policy` (COOP) e `Cross-Origin-Embedder-Policy` (COEP) são essenciais para habilitar recursos como `SharedArrayBuffer`, que é utilizado pelo WASM para threads e memória compartilhada.

Conteúdo do `vercel.json`:

```json
{
  "installCommand": "npm install",
  "buildCommand": "bash scripts/vercel-build.sh",
  "outputDirectory": "dist",
  "headers": [
    {
      "source": "/(.*)",
      "headers": [
        {
          "key": "Cross-Origin-Opener-Policy",
          "value": "same-origin"
        },
        {
          "key": "Cross-Origin-Embedder-Policy",
          "value": "require-corp"
        },
        {
          "key": "Cross-Origin-Resource-Policy",
          "value": "same-origin"
        }
      ]
    }
  ]
}
```

*   `installCommand`: Define o comando para instalar as dependências (`npm install`).
*   `buildCommand`: Aponta para o nosso script de build customizado (`bash scripts/vercel-build.sh`).
*   `outputDirectory`: Especifica que os arquivos de build serão gerados na pasta `dist`.
*   `headers`: Configura os cabeçalhos COOP e COEP para todas as rotas, garantindo a funcionalidade do WASM com threads.

### 4.2. Script de Build Customizado (`scripts/vercel-build.sh`)

O projeto Aero original requer o Rust e `wasm-pack` para compilar o WebAssembly. Como o ambiente de build padrão do Vercel não inclui o Rust, criamos um script simplificado que foca no build do frontend web, utilizando os módulos WASM pré-compilados que já estão no repositório ou que seriam gerados por um build anterior com Rust.

Conteúdo do `scripts/vercel-build.sh`:

```bash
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
```

Este script garante que as dependências sejam instaladas e que o comando `npm run build` (que corresponde a `vite build` para o frontend web) seja executado, gerando os arquivos estáticos necessários para o deploy.

## 5. Deploy no Vercel

Você pode fazer o deploy do projeto no Vercel de duas maneiras principais: via Vercel CLI ou via integração GitHub.

### 5.1. Deploy via Vercel CLI

1.  **Instale o Vercel CLI (se ainda não o fez):**
    ```bash
    npm i -g vercel
    ```

2.  **Navegue até a pasta raiz do projeto Aero:**
    ```bash
    cd /caminho/para/seu/projeto/aero
    ```

3.  **Faça o deploy:**
    ```bash
    vercel
    ```
    Siga as instruções no terminal. O Vercel detectará automaticamente as configurações do `vercel.json`.

### 5.2. Deploy via Integração GitHub

Esta é a forma recomendada para deploys contínuos.

1.  **Faça um fork do repositório Aero** para sua conta GitHub.
2.  **No painel do Vercel**, importe o novo repositório forkeado.
3.  **Durante a configuração do projeto no Vercel:**
    *   **Root Directory:** Certifique-se de que o diretório raiz do projeto esteja configurado corretamente (geralmente `/`).
    *   **Build Command:** O Vercel deve detectar automaticamente `bash scripts/vercel-build.sh` do `vercel.json`.
    *   **Output Directory:** O Vercel deve detectar automaticamente `dist` do `vercel.json`.
    *   **Environment Variables:** Não são necessárias variáveis de ambiente específicas para este deploy básico do frontend.
4.  **Clique em 
