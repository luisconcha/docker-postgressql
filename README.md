# 🐘 PostgreSQL - Ambiente de Desenvolvimento com Docker

![Docker](https://img.shields.io/badge/Docker-2CA5E0?logo=docker&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?logo=postgresql&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4E4E4E?&logo=gnu-bash&logoColor=white)
![Docker Compose](https://img.shields.io/badge/Docker_Compose-2CA5E0?&logo=docker&logoColor=white)
![Status](https://img.shields.io/badge/status-Em%20Desenvolvimento-yellow?)

Este diretório contém a configuração do banco de dados PostgreSQL, com suporte a **múltiplos bancos de dados** (ex: produção e teste), inicializados automaticamente ao subir os containers.

---

## 📁 Estrutura do Diretório

```bash
docker-postgressql/
├── .env                     # Variáveis de ambiente (não versionado)
├── env.postgres.example     # Template para .env
├── create-database.sh       # Script de inicialização automática
├── docker-compose.yml       # Definição do serviço PostgreSQL
└── .gitignore               # Ignora arquivos sensíveis
```

---

## 🚀 Como Usar

### 1. Configuração Inicial do Ambiente

- Crie o arquivo .env a partir do template:

```bash
cp docker-postgressql/env.postgres.example docker-postgressql/.env
```

### 2. Configure as variáveis no arquivo docker/.env (Ex.):

```bash
# Usuário/senha do administrador (superusuário)
POSTGRES_USER=sauron
POSTGRES_PASSWORD=sauron

# Bancos a serem criados automaticamente
POSTGRES_MULTIPLE_DATABASES=db_01,db_02_test

# Senhas para cada banco (formato: banco:senha,banco:senha,...)
POSTGRES_DB_PASSWORDS=db_01:sauron_prd,db_02_test:sauron_test

# Porta do PostgreSQL no host (padrão: 5432)
POSTGRES_PORT=5432

```

### 3. Subir o serviço

```bash
cd docker-postgressql
docker-compose up -d
```

---

## 🔐 Acesso aos Bancos

| Banco      | Usuário    | Senha       | Porta | Host      |
| ---------- | ---------- | ----------- | ----- | --------- |
| db_01      | db_01      | sauron_prd  | 5432  | localhost |
| db_02_test | db_02_test | sauron_test | 5432  | localhost |

---

## 💾 Persistência de Dados

> Os dados são persistidos em um **volume nomeado** gerenciado pelo Docker. O nome do volume é gerado automaticamente como: <nome_do_projeto>\_pg_boilerplate_data.
>
> > Onde `<nome_do_projeto>` é o nome da pasta onde está o `docker-compose.yml`.

```bash
# Lista todos os volumes do projeto atual
docker volume ls -f name=$(basename $(pwd))
```

---

## 🛡️ Segurança

- Nenhum usuário de aplicação é SUPERUSER, apenas o administrador (POSTGRES_USER).
- Senhas são definidas via .env.
- Script de inicialização roda apenas na primeira execução.
- Imagem oficial do PostgreSQL.

---

## 📦 Exemplo de integração com FastAPI

```sh
DATABASE_URL = "postgresql://db_01:sauron_prd@localhost:5432/db_01"
TEST_DATABASE_URL = "postgresql://db_02_test:sauron_test@localhost:5432/db_02_test"
```

## 🙌 Créditos

Este ambiente foi desenvolvido por **Luis Alberto Concha Curay** e construído com foco em:

- **Boas práticas de DevOps**
- **Segurança**
- **Reprodutibilidade**
- **Escalabilidade**
- **Automação**
- **Simplicidade**

> 📌 Se você está usando este template, sinta-se à vontade para adaptá-lo, melhorá-lo e contribuir.
