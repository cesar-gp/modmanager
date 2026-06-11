# List of modloaders for which the mods should be downloaded.
#
# Examples: [minecraft] [fabric] [forge] [neoforge] [quilt]
#           [\"fabric\", \"neoforge\"]
LOADER="fabric"

# List of Minecraft versions for which the mod should be
# downloaded.
#
# Examples: [1.20.1] [1.21.1] [1.12.2]
#           [\"1.20.1\", \"1.21.1\"]
MINECRAFT_VERSION="1.20.1"

# Name of the table that contains the 'slug', 'url' and
# 'force_all_environments' variables for all the mods.
#
# Examples: [moddatabase.modtable] [mods.mod]
SOURCE_TABLE="mods.mod"

# MariaDB user without password that has the SELECT
# permission on the mod table.
# 
# Examples: [public] [reader] [unprotected]
MARIADB_USER="public"