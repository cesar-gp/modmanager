# Functions

decode_url () {
	# Omits the percent code in every character
	# and transforms prepends a hex escape code
	# to the number itself.
	#
	# Source: https://askubuntu.com/a/534224
	# Author: https://askubuntu.com/users/158897/loentar

	echo -e "${1//%/\\x}"
}

final_msg () {
	# Final message shown before exiting the program.

	echo ""
	echo "Descargas totales: ${TOTAL} de ${MODCOUNT}."
	echo "Completadas:       ${SUCCEEDED}."
	echo "Omitidos:          ${OMITTED}."
	echo "Errores:           ${FAILED}."
}

# Entry point

# Name arguments
DESTINATION_FOLDER="$1"
ENVIRONMENT="$2"

# Apply configuration
source config.sh

# Trap exit signals to execute 'final_msg' before exiting,
# even on unexpected interruption of the process.
trap 'final_msg; exit 1' HUP INT TERM

# Get mod count.
MODCOUNT=$(mariadb -u ${MARIADB_USER} -sse "SELECT COUNT(*) FROM ${SOURCE_TABLE};")
if [ ${MODCOUNT} -eq 0 ]; then
	echo "La lista de mods para descargar está vacía."
	exit 1
fi

# Get mod list.
MODLIST=$(mariadb -u ${MARIADB_USER} -sse "SELECT slug, url, force_all_environments FROM ${SOURCE_TABLE};")

# Check if a destination folder has been provided.
if [ -z "${DESTINATION_FOLDER}" ]; then
	echo "Por favor, usa '$0 [carpeta]' para indicar la carpeta de destino."
	exit 2
fi

# Check if the destination folder already exists.
if [ -d "${DESTINATION_FOLDER}" ] || [ -f "${DESTINATION_FOLDER}" ]; then
	echo "Ya existe la carpeta o archivo '${DESTINATION_FOLDER}'."

	if ! ask "¿Estás seguro de que quieres continuar?" "n"; then
		echo "Operación cancelada por el usuario."
		exit 3
	fi
fi

# Create destination folder.
mkdir -p "${DESTINATION_FOLDER}"

FAILED=0
SUCCEEDED=0
OMITTED=0
TOTAL=0
while read l; do
	# Retrieve data from SQL table.
	SLUG=$(echo ${l} | awk '{print $1;}')
	URL=$(echo ${l} | awk '{print $2;}')
	FORCE_ALL_ENVIRONMENTS=$(echo ${l} | awk '{print $3;}')

	# Retrieve version and download data.
	printf "[$((${TOTAL} + 1))/${MODCOUNT}] "
	if [ ${URL} == "NULL" ]; then
		# Retrieve mod name and environments.
		MOD_DATA=$(curl "https://api.modrinth.com/v2/project/${SLUG}" \
			2>/dev/null)
		NAME=$(echo "${MOD_DATA}" | jq ".title")
		CLIENT=$(echo "${MOD_DATA}" | jq ".client_side")
		SERVER=$(echo "${MOD_DATA}" | jq ".server_side")

		# Trim quotes.
		NAME=${NAME:1:-1}
		CLIENT=${CLIENT:1:-1}
		SERVER=${SERVER:1:-1}

		# Check if environment is the same as the target one
		if [ "${FORCE_ALL_ENVIRONMENTS}" == "0" ]; then
			if [ "${CLIENT}" == "unsupported" ] && [ "${ENVIRONMENT}" == "client" ]; then
				echo "Omitiendo ${NAME}: no es un mod de cliente."
				echo ""

				((TOTAL++))
				((OMITTED++))
				continue
			elif [ "${SERVER}" == "unsupported" ] && [ "${ENVIRONMENT}" == "server" ]; then
				echo "Omitiendo ${NAME}: no es un mod de server."
				echo ""

				((TOTAL++))
				((OMITTED++))
				continue
			fi
		else
			printf "[Descarga forzada] "
		fi

		# Retrieve version download URL and metadata from Modrinth.
		VERSION_DATA=$(curl "https://api.modrinth.com/v2/project/${SLUG}/version?loaders=%5B%22${LOADER}%22%5D&game_versions=%5B%22${MINECRAFT_VERSION}%22%5D" \
			2>/dev/null | jq ".[0]")
		VERSION=$(echo ${VERSION_DATA} | jq ".version_number")
		URL=$(echo ${VERSION_DATA} | jq ".files[0].url")

		# Trim quotes.
		VERSION=${VERSION:1:-1}
		URL=${URL:1:-1}

		# Get mod remote filename.
		DELIMITER="/"
		FILENAME=$(decode_url ${URL##*${DELIMITER}})

		# Print download info.
		echo "Descargando ${NAME} v${VERSION} desde Modrinth..."
	else
		# Get mod remote filename.
		DELIMITER="/"
		FILENAME=$(decode_url ${URL##*${DELIMITER}})

		# Print download info.
		echo "Descargando '${SLUG}' desde una URL personalizada..."
	fi

	# Print URL above the curl table.
	echo ""
	echo "${URL:0:70}..."

	# Download the mod.
	curl -o "${FILENAME}" --output-dir "${DESTINATION_FOLDER}" "${URL}"

	# Check if the download succeeded or failed.
	if [ $? -eq 0 ]; then
		((SUCCEEDED++))
	else
		((FAILED++))
	fi

	# Print separation lines.
	echo ""
	echo ""

	((TOTAL++))
done <<< ${MODLIST}

final_msg