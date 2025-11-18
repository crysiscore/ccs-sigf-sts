# SIGF-STS – Sistema de Gestão de Férias

Aplicação web utilizada pelo Centro de Coordenação da Saúde para gerir pedidos de férias dos colaboradores do STS. O projeto contém:

- **Frontend React + Tailwind** com painel para RH, Administração e Supervisores.
- **Backend Node/Express + PostgreSQL** para autenticação via Microsoft 365, provisionamento automático de trabalhadores/utilizadores, gestão de unidades sanitárias, sectores, notificações e pedidos de férias.

## Pré-requisitos

- Node.js LTS (18+) e npm.
- Docker/Docker Compose (para subir a base de dados localmente).
- Conta Microsoft 365/Azure AD configurada no `.env`.

## Como executar

1. Instale dependências:
   ```bash
   npm install
   ```
2. Inicialize a base de dados local:
   ```bash
   cd src/backend/database
   docker-compose up -d
   ```
3. Inicie o backend:
   ```bash
   cd ../../..
   npm run backend
   ```
4. Inicie o frontend:
   ```bash
   npm start
   ```
5. Aceda a <http://localhost:3000> e autentique-se com a conta Microsoft corporativa.

## Principais funcionalidades

- Provisionamento automático de trabalhadores/utilizadores após o login Azure.
- Gestão de sectores, unidades sanitárias, supervisores e saldos de férias.
- Pedidos de férias com cálculo automático de dias úteis/feriados, aprovações e notificações.
- Relatórios mensais, exportações e calendário anual.
- Centro de notificações com filtros, paginação e indicadores de não lidos.

## Licença

MIT © Centro de Coordenação da Saúde. O projeto reutiliza partes do template “bGreen” e foi adaptado para o SIGF-STS.
