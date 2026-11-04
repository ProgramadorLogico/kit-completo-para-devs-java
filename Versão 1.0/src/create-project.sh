# Para se ocorer um erro
set -e

# Variáveis
versao="Indefinido"

# Pede o nome do projeto
read -p "Digite o nome do projeto: " projeto

# Verifica se a pasta do projeto já existe
if [[ -d "$projeto" ]]; then
	echo "A pasta do projeto já existe na pasta atual"
else
	mkdir "$projeto"
	cd "$projeto"
fi

# Pede se quer ou não criar pasta de versão
echo "1 - Criar pasta para a versão atual (Recomendado)"
echo "2 - Continuar sem criar pasta para projeto"
read -p "Escolha uma das opções acima: " opcao

# Verifica a opção escolhida
if [[ "$opcao" = "1" ]]; then
	read -p "Digite o nome da versão: " versao
	mkdir "$versao"
	cd "$versao"
	touch VERSAO.md
elif [[ "$opcao" = "2" ]]; then
	echo "Continuando sem pasta de versão"
else
	echo "Você não escolheu uma opção válida!"
fi 

# Criar as pastas padrão
mkdir src
mkdir dist
mkdir ".project-config"

# Pede o nome da classe principal
read -p "Digite o nome da classe principal: " classe

# Criar arquivos padrão
touch "src/$classe.java"

# Cria arquivos de configuração
echo "$projeto" > ".project-config/nome.txt"
echo "$versao" > ".project-config/versao.txt"
echo "$classe" > ".project-config/classe.txt"

# Cria o arquivo de build
cat << 'EOF' > builder.sh
# Para se ocorrer erros
set -e

# Variáveis
CLASSE="Main"

# Tenta carregar os arquivos
if [[ -d ".project-config" ]]; then
    CLASSE=$(cat ".project-config/classe.txt")
else
    echo "Pasta de configuração não encontrada"
    read -p "Digite o nome da classe principal: " CLASSE
fi

# Verifica se a pasta bin existe
if [[ -d bin ]]; then
	rm -rf bin
	mkdir bin
else
	mkdir bin
fi

# Pede o que fazer
echo "1 - Iniciar copilação"
echo "0 - Abortar"
read -p "Escolha a opção desejada: " opcao

# Válida a opção
if [[ "$opcao" = "1" ]]; then
	find src -name "*.java" | xargs javac -d bin
	echo ""
	java -cp bin "$CLASSE"
	echo ""
	read -p "Pressione ENTER para finalizar..."
elif [[ "$opcao" = "0" ]]; then
	echo "Abortando"
	exit 0
else
	echo "Nenhuma opção válida escolhida"
	exit 1
fi
EOF

# Dá permissão de execução ao script
chmod +x builder.sh
