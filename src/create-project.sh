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
	mkdir "$projeto"
	cd "$projeto"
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

	versaoDir="v - $versao"
	mkdir "$versaoDir" "$versaoDir/src" "$versaoDir/dist" "$versaoDir/docs" "dist" "$configDir" "docs"
	echo "$versao" > "$configDir/versao.txt"
	read -p "Escreva uma breve descrição da versão: " descricao
	
cat << EOF > "$versaoDir/VERSAO.md"
# Versão $versao

$descricao
EOF
else
	mkdir src dist docs "$configDir"
fi

# ===== Classe =====
# Pede o nome da classe principal, então verifica se está vazia, se estiver, ele define como Main,
# depois ele salva no arquivo de configuração

read -p "Digite o nome da classe principal: " classe

if [[ "$classe" = "" ]]; then
	echo "A classe não pode estar vazia! Definindo como Main"
	classe="Main"
fi

echo "$classe" > "$configDir/classe.txt"

# ===== Criação de README =====
# Pede se deseja criar um README, se sim, ele pede o conteúdo do README e depois o gera

read -p "Deseja criar o arquivo README.md? [s / n] " opcao
 
if [[ "$opcao" = "s" ]]; then
	read -p "Digite uma breve descrição do projeto: " descricao
	
cat << EOF > README.md
# README de $projeto

$descricao
EOF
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
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/mit.txt"
			licenca="mit"
			echo "$licenca" > "$configDir/licenca.txt"
			;;
		"2")
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/apache-2.0.txt"
			licenca="apache2"
			echo "$licenca" > "$configDir/licenca.txt"
			;;
		"3")
			curl -L -s -o LICENSE "https://www.gnu.org/licenses/gpl-3.0.txt"
			licenca="gpl3"
			echo "$licenca" > "$configDir/licenca.txt"
			;;
		"4")
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/bsd-3-clause.txt"
			licenca="clause"
			echo "$licenca" > "$configDir/licenca.txt"
			;;
		"5")
			curl -L -s -o LICENSE "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/isc.txt"
			licenca="isc"
			echo "$licenca" > "$configDir/licenca.txt"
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
	echo "$pacote" > "$configDir/pacote.txt"
fi

# ===== Arquivo de build =====
# Pede se o usuário quer um arquivo de construção, se sim, ele copia o arquivo de sua pasta de templates e manda para a do projeto
# logo em seguida, dá permissão de execução a ele.

read -p "Você deseja ter um arquivo de build para seu projeto (builder.sh) [ s / n ] " opcao

if [[ "$opcao" = "s" ]]; then
	cp "$HOME/$templatesDir/builder.sh" .
	chmod +x "builder.sh"
fi
