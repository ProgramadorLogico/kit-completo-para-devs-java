#!/usr/bin/env bash
set -e

# ===== Variáveis =====
classe=""
versao=""
versaoDir=""
pacote=""
projeto=""
configDir=".project-config"
licenca=""
templatesDir="$HOME/.kit-completo-para-devs-java"

# ===== Funções de Configuração =====

configurar_classe() {
	read -p "Digite o nome da classe principal: " classe

	if [[ -z "$classe" ]]; then
		echo "A classe não pode estar vazia!"
		printf "Definindo como Main... "
		classe="Main"
		echo "[SUCESSO]"
	fi

	printf "Escrevendo dados da classe... "
	printf '%s\n' "$classe" > "$configDir/classe.txt"
	echo "[SUCESSO]"
}

configurar_pacote() {
	read -p "Deseja criar um pacote? [s / n] " opcao

	if [[ "${opcao,,}" = "s" ]]; then
		read -p "Digite o pacote (ex: com.exemplo): " pacote
		printf "Escrevendo dados do pacote... "
		printf '%s\n' "$pacote" > "$configDir/pacote.txt"
		echo "[SUCESSO]"
	fi
}

configurar_readme() {
	local destino="$1"
	read -p "Deseja criar o arquivo README.md? [s / n] " opcao

	if [[ "${opcao,,}" = "s" ]]; then
		read -p "Digite uma breve descrição do projeto: " descricao
		printf "Escrevendo README.md... "
		cat << EOF > "$destino/README.md"
# README de $projeto

$descricao
EOF
		echo "[SUCESSO]"
	fi
}

configurar_licenca() {
	local destino_licenca="$1"
	local destino_config="$2"

	read -p "Deseja um arquivo de licença? [s / n] " opcao

	if [[ "${opcao,,}" = "s" ]]; then
		printf "1 - MIT License\n2 - Apache License 2.0\n3 - GNU General Public License v3.0 (GPL-3.0)\n4 - BSD 3-Clause License\n5 - ISC License\n"
		read -p "Escolha uma licença acima: " escolha_licenca

		local url=""
		case "$escolha_licenca" in
			"1")
				licenca="mit"
				url="https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/mit.txt"
				;;
			"2")
				licenca="apache2"
				url="https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/apache-2.0.txt"
				;;
			"3")
				licenca="gpl3"
				url="https://www.gnu.org/licenses/gpl-3.0.txt"
				;;
			"4")
				licenca="clause"
				url="https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/bsd-3-clause.txt"
				;;
			"5")
				licenca="isc"
				url="https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/isc.txt"
				;;
			*)
				echo "Opção inválida! Nenhuma licença foi criada."
				return
				;;
		esac

		printf "Baixando a licença %s... " "$licenca"
		if curl -fsSL "$url" -o "$destino_licenca/LICENSE" 2>/dev/null; then
			printf '%s\n' "$licenca" > "$destino_config/licenca.txt"
			echo "[SUCESSO]"
		else
			echo "[FALHA]"
			echo "Não foi possível baixar a licença. Verifique sua conexão."
			licenca=""
		fi
	fi
}

configurar_builder() {
	read -p "Você deseja ter um arquivo de build para seu projeto (builder.sh)? [s / n] " opcao

	if [[ "${opcao,,}" = "s" ]]; then
		if [[ ! -f "$templatesDir/builder.sh" ]]; then
			echo "[ERRO] Arquivo $templatesDir/builder.sh não encontrado!"
			return 1
		fi

		printf "Copiando builder.sh... "
		cp "$templatesDir/builder.sh" .
		echo "[SUCESSO]"

		printf "Permitindo execução do builder.sh... "
		chmod +x "builder.sh"
		echo "[SUCESSO]"
	fi
}

# ===== Criação do Projeto (Fora do bloco de versão) =====
read -p "Qual será o nome do projeto? " projeto

if [[ -z "$projeto" ]]; then
	echo "O nome do projeto não pode estar vazio"
	exit 1
fi

if [[ -d "$projeto" ]]; then
	echo "O projeto a ser criado já possui uma pasta de mesmo nome"
	exit 1
else
	printf "Criando a pasta do projeto... "
	mkdir -p "$projeto"
	cd "$projeto"
	echo "[SUCESSO]"
fi

# ===== Criação de Pasta de Versão vs Projeto Simples =====
read -p "Deseja criar uma pasta de versão? [s / n] " opcao

if [[ "${opcao,,}" = "s" ]]; then
	read -p "Digite a versão: " versao

	if [[ -z "$versao" ]]; then
		echo "Você não pode criar uma versão vazia! Definindo como 1.0"
		versao="1.0"
	fi

	versaoDir="v - $versao"
	printf "Criando pastas e diretórios da versão... "
	mkdir -p "$versaoDir" "dist" "docs"
	cd "$versaoDir"
	mkdir -p "src" "dist" "docs" "$configDir"
	printf '%s\n' "$versao" > "$configDir/versao.txt"
	echo "[SUCESSO]"

	read -p "Escreva uma breve descrição da versão: " descricao_versao
	printf "Criando VERSAO.md... "
	cat << EOF > "VERSAO.md"
# Versão $versao

$descricao_versao
EOF
	echo "[SUCESSO]"

	# Tudo que pertence ao projeto/versão executado dentro do fluxo de versão:
	# README e LICENSE ficam na raiz do projeto (..), enquanto classe, pacote e builder ficam na pasta da versão (.)
	configurar_readme ".."
	configurar_licenca ".." "$configDir"
	configurar_classe
	configurar_pacote
	configurar_builder

else
	printf "Criando diretórios... "
	mkdir -p "src" "dist" "docs" "$configDir"
	echo "[SUCESSO]"

	# Tudo executado no fluxo sem pasta de versão (tudo na raiz do projeto):
	configurar_readme "."
	configurar_licenca "." "$configDir"
	configurar_classe
	configurar_pacote
	configurar_builder
fi

# ===== Resumo Final (Fora do bloco de versão) =====
echo ""
echo "===== Informações ====="
echo "Nome do projeto: $projeto"
echo "Versão atual: ${versao:-Nenhuma}"
echo "Licença: ${licenca:-Nenhuma}"
echo "Classe principal: $classe"
echo "Pacote: ${pacote:-Nenhum}"
echo ""
echo "Tudo pode ser alterado manualmente"
read -p "Pressione ENTER para finalizar..."
