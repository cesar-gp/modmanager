# Minecraft mod downloader

Script that retrieves mod names and URLs from a MariaDB database and downloads them in bulk.

## Preparation

The script is portable, but assumes the existence of a MariaDB database and a table of mods inside of it. Before executing, one should follow these steps:

1.	Install a MariaDB database on your computer.
2.	Inside the database, create a table with the columns `slug`, `url` and `force_all_environments`.
	- `slug`: short name of the mod in its *Modrinth* URL.
	- `url`: download URL, `NULL` to download from Modrinth.
	- `force_all_environments`: `TRUE` downloads it for client and server, `FALSE` autodetects and downloads only for the correct environments.
3.	Create a MariaDB user without password that has access to the table.
4.	[Configure](#configuration) the download editing *config.sh*.
5.	Execute `modmanager [folder] (environment)`

## Configuration

The script can be configured modifying the values in *config.sh*:

-	`LOADER`: modloader list.
-	`MINECRAFT_VERSION`: minecraft version used in the server.
-	`SOURCE_TABLE`: name of the MariaDB table that contains the mods.
-	`MARIADB_TABLE`: name of the MariaDB user that can access the table without a password.

## Usage

The script can be used with a compulsory argument and an optional one:

1.	`folder`: (compulsory) name of the output folder. If it doesn't exist, it will be created.
2.	`environment`: (optional) `client` for client, `server` for server. Any other value, including none, downloads both environments on the same folder.

## Dependencies

- [`ask`](https://github.com/cesar-gp/ask): asks a yes/no question to the user.