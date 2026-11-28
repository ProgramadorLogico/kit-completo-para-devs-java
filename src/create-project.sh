#!/usr/bin/env bash

# Para caso algum erro aconteça
set -e

# Variáveis
classe=""
versao=""
versaoDir=""
pacote=""
projeto=""
configDir=".project-config"
licenca=""
templatesDir=".kit-completo-para-devs-java"

# ===== Criação do projeto =====
# Pede o nome do projeto, verifica se o nome do projeto está vazio, se sim, mostra um erro e então fecha senão, pede o diretório de destino
# se o destino existir, entra na pasta de destino, já se estiver vazio, ele cria no diretório padrão, se nenhum desses for válido, ele
# mostra um aviso e para a criação. Agora ele vê se a pasta do projeto já existe, se sim, ele mostra um aviso e para senão ele cria a pasta
# normalmente e entra nela.

read -p "Qual será o nome do projeto? " projeto

if [[ "$projeto" = "" ]]; then
	echo "O nome do projeto não pode estar vazio"
	exit 1
fi

if [[ -d "$projeto" ]]; then
	echo "O projeto a ser criado já possui uma pasta de mesmo nome"
	exit 1
else
	printf "Criando a pasta do projeto... "
	mkdir "$projeto"
	cd "$projeto"
	echo "[SUCESSO]"
fi

# ===== Criação de pasta de versão ===== 
# Pede se o usuário deseja criar uma pasta de versão, se sim, ele cria a pasta conforme o nome da versão escolhida, mas, caso o nome
# Da versão esteja vazia, ele mostra um aviso e defini como 1.0 automaticamente, evitando quebrar o script de criação no meio do caminho

read -p "Deseja criar uma pasta de versão? [s / n] " opcao

if [[ "$opcao" = "s" ]]; then
	read -p "Digite a versão: " versao

	if [[ "$versao" = "" ]]; then
		echo "Você não pode criar uma versão vazia! definindo como 1.0"
		versao="1.0"
	fi

	printf "Criando dados de versão... "
	versaoDir="v - $versao"
	echo "[SUCESSO]"
	printf "Criando pastas e diretórios... "
	mkdir "$versaoDir" "$versaoDir/src" "$versaoDir/dist" "$versaoDir/docs" "dist" "$configDir" "docs"
	echo "$versao" > "$configDir/versao.txt"
	echo "[SUCESSO]"
	read -p "Escreva uma breve descrição da versão: " descricao

	printf "Fazendo a escritura do README.md... "
cat << EOF > "$versaoDir/VERSAO.md"
# Versão $versao

$descricao
EOF
	echo "[SUCESSO]"
else
	printf "Criando diretórios... "
	mkdir src dist docs "$configDir"
	echo "[SUCESSO]"
fi

# ===== Classe =====
# Pede o nome da classe principal, então verifica se está vazia, se estiver, ele define como Main,
# depois ele salva no arquivo de configuração

read -p "Digite o nome da classe principal: " classe

if [[ "$classe" = "" ]]; then
	echo "A classe não pode estar vazia!"
	printf " Definindo como Main... "
	classe="Main"
	echo "[SUCESSO]"
fi

printf "Escrevendo dados... "
echo "$classe" > "$configDir/classe.txt"
echo "[SUCESSO]"

# ===== Criação de README =====
# Pede se deseja criar um README, se sim, ele pede o conteúdo do README e depois o gera

read -p "Deseja criar o arquivo README.md? [s / n] " opcao
 
if [[ "$opcao" = "s" ]]; then
	read -p "Digite uma breve descrição do projeto: " descricao

	printf "Escrevendo dados... "
cat << EOF > README.md
# README de $projeto

$descricao
EOF
	echo "[SUCESSO]"
fi

# ===== Licença =====
# Pede se deseja uma licença, se sim, ele mostra todas as licenças e pede uma, conforme o resultado,
# As licenças são baixadas de suas fontes para o projeto, se nenhuma válida for escolhida, então ele
# não cria nenhuma licença.
 
read -p "Deseja um arquivo de licença? [s / n] " opcao
 
if [[ "$opcao" = "s" ]]; then
	echo -e "1 - MIT License\n2 - Apache License 2.0\n3 - GNU General Public License v3.0 (GPL-3.0)\n4 - BSD 3-Clause License\n5 - ISC License"
	read -p "Escolha uma licença acima: " opcao

	case "$opcao" in
		"1")
			licenca="mit"
			printf "Baixando a licença $licenca... "
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/mit.txt"
			echo "$licenca" > "$configDir/licenca.txt"
			echo "[SUCESSO]"
			;;
		"2")
			licenca="apache2"
			printf "Baixando a licença $licenca... "
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/apache-2.0.txt"
			echo "$licenca" > "$configDir/licenca.txt"
			echo "[SUCESSO]"
			;;
		"3")
			licenca="gpl3"
			printf "Baixando a licença $licenca... "
			curl -L -s -o LICENSE "https://www.gnu.org/licenses/gpl-3.0.txt"
			echo "$licenca" > "$configDir/licenca.txt"
			echo "[SUCESSO]"
			;;
		"4")
			licenca="clause"
			printf "Baixando a licença $licenca... "
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/bsd-3-clause.txt"
			echo "$licenca" > "$configDir/licenca.txt"
			echo "[SUCESSO]"
			;;
		"5")
			licenca="isc"
			printf "Baixando a licença $licenca... "
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/isc.txt"
			echo "$licenca" > "$configDir/licenca.txt"
			echo "[SUCESSO]"
			;;
		*)
			echo "Opção inválida!"
			;;
	esac
fi

# ===== Criação de pacote =====
# Pede se deseja criar um pacote, se sim, ele pede o pacote depois salva em um arquivo

read -p "Deseja criar um pacote? [s / n] " opcao

if [[ "$opcao" = "s" ]]; then
	read -p "Digite o pacote: " pacote
	printf "Escrevendo dados... "
	echo "$pacote" > "$configDir/pacote.txt"
	echo "[SUCESSO]"
fi

# ===== Arquivo de build =====
# Pede se o usuário quer um arquivo de construção, se sim, ele copia o arquivo de sua pasta de templates e manda para a do projeto
# logo em seguida, dá permissão de execução a ele.

read -p "Você deseja ter um arquivo de build para seu projeto (builder.sh) [s / n] " opcao

if [[ "$opcao" = "s" ]]; then
	printf "Copiando dados... " 
	cp "$HOME/$templatesDir/builder.sh" .
	echo "[SUCESSO]"
	printf "Permitindo execução de arquivos... "
	chmod +x "builder.sh"
	echo "[SUCESSO]"
fi

echo ""
echo "===== Informações ====="
echo "Nome do projeto: $projeto"
echo "Versão atual: $versao"
echo "Licença: $licenca"
echo "Classe principal: $classe"
echo "Pacote: $pacote"
echo ""
read -p "Pressione ENTER para finalizar..."

