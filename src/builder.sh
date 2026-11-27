# Para se ocorrer erros
set -e

# Variáveis
CLASSE="Main"
pastaC=".project-config"

# Tenta carregar o arquivo de classe
if [[ -d "$pastaC" ]]; then
	CLASSE=$(cat ".project-config/classe.txt")
else
	echo "Pasta de configuração não encontrada"
	read -p "Digite o nome da classe principal: " CLASSE

	# Verifica se a pasta de configuração existe existe
	if [[ -d "$pastaC" ]]; then
		echo "$classe" > "$pastaC/classe.txt"
	else
		mkdir "$pastaC" 
		echo "$classe" > "$pastaC/classe.txt"
	fi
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
