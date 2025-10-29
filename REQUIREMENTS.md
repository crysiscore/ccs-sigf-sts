Cria Criar o módulo principal: Gestão de Unidades Sanitárias ( Disponivel apenas para perfil ADMIN e RH e)
    -SubMenu: Provincias - Na mesma Pagina Listar, Adicionar, Modificar, Desactivar
    -SubMenu: Distritos - Na mesma Pagina Listar, Adicionar, Modificar, Desactivar
    -SubMenu: Unidades Sanitarias - Na mesma Pagina Listar, Adicionar, Modificar, Desactivar


Crie igualmente na Base de dados as seguintes tabelas:
tabela Provincia(id,Nome) 
 tabela Distrito(id,Nome) 
unidade_sanitaria(id,provincia_id, distrito_id,Nome) sendo Campos provincia_id, distrito_id chaves estrangeiras das tabelas Provincia e Distrito respectivamente.

 Dados Iniciais (Seeders)

Adicionar valores genéricos iniciais para permitir associação imediata com trabalhadores:
-- Provincia
INSERT INTO provincia (nome) VALUES ('Genérica');

-- Distrito
INSERT INTO distrito (nome) VALUES ('Genérico');

-- Unidade Sanitária
INSERT INTO unidade_sanitaria (provincia_id, distrito_id, nome)
VALUES (1, 1, 'Unidade Sanitária Genérica');



Fluxo de Implementação:
	1.	Página “Novo Trabalhador”
	•	Adicionar campo Unidade Sanitária (Dropdown obrigatório).
	•	O campo deve listar todas as unidades sanitárias registadas na base de dados.
	•	O Dropdown deve permitir pesquisa (autocomplete).
	2.	Listagem de Trabalhadores
	•	Adicionar coluna “Unidade Sanitária”, exibindo o nome da unidade associada.
	•	Adicionar filtro por Unidade Sanitária.
	3.	Base de Dados (tabela workers)
	•	Alterar a coluna unit para passar a ser uma chave estrangeira referenciando unidade_sanitaria(id).
	•	Atualizar os registos existentes para associar, por defeito, à unidade sanitária genérica criada no seeder:


 Comportamento e Regras
	•	Apenas ADMIN e RH podem criar, modificar ou desativar Províncias, Distritos e Unidades Sanitárias.
	•	Todos os trabalhadores devem estar associados obrigatoriamente a uma Unidade Sanitária.
	•	A interface de edição de trabalhador deve permitir alterar a Unidade Sanitária associada.