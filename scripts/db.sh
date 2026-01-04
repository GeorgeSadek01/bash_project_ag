#!/bin/bash

db_dir="../databases"

# check if databases directory not exists, create it
if [ ! -d "$db_dir" ]; then
	mkdir -p "$db_dir"
fi
# make sure db_errors{timestamp}.log
# Unique log file for each run
timestamp=$(date +%Y%m%d%H%M%S)
touch "$db_dir/db_errors_$timestamp.log"

# Main menu loop
while true; do
	echo "=========================================="
    echo "ǁ     Database Management System         ǁ"
    echo "=========================================="
    echo "ǁ1) Create Database                      ǁ"
    echo "ǁ2) List Databases                       ǁ"
    echo "ǁ3) Connect to Database                  ǁ"
    echo "ǁ4) Delete Database                      ǁ"
    echo "ǁ5) Exit                                 ǁ"
    echo "=========================================="
    read -r -p "Enter your choice: " choice

	case $choice in
	# Create DB
	1)
		# check databases directory exists or not databases created
		if [ ! -d "$db_dir" ] ; then
			continue
		fi
		read -r -p "Enter database name: " db_name
		# Check for only alphabetic characters and underscores, minimum two characters, starting with a letter
		if [[ ! "$db_name" =~ ^[a-zA-Z][a-zA-Z_]+$ ]]; then
			echo "Invalid database name. Use only letters and underscores. (Minimum two characters, starting with a letter)."
		# Check if database exists
		elif [ -d "$db_dir/$db_name" ]; then
			echo "Database '$db_name' already exists. (choose a different name or connect to the existing)."
		else
			# Create database (with error logging)
			if mkdir "$db_dir/$db_name" 2>>"$db_dir/db_errors_$timestamp.log"; then
				echo "Database '$db_name' created successfully."
			else
				echo "Failed to create database '$db_name'. Check db_errors_$timestamp.log for details."
				
			fi
		fi
		;;
	2)
		# check for directories only (ignore files such as logs)
		# shopt to avoid error if no directories
		shopt -s nullglob
		db_dirs=("$db_dir"/*/)
		shopt -u nullglob
		if [ ! -d "$db_dir" ] || [ ${#db_dirs[@]} -eq 0 ]; then
			echo "No databases found. Please create one first."
			
			continue
		fi
		# List DBs
		echo "Available Databases:"
		i=1
		for db in "${db_dirs[@]}"; do
			echo "$i - $(basename "$db")"
			((i++))
		done
		
		;;
	3)
		# check for directories only (ignore files such as logs)
		shopt -s nullglob
		db_dirs=("$db_dir"/*/)
		shopt -u nullglob
		if [ ! -d "$db_dir" ] || [ ${#db_dirs[@]} -eq 0 ]; then
			echo "No databases found. Please create one first."
			
			continue
		fi

		# get databases
		databases=()
		for db in "${db_dirs[@]}"; do
			databases+=("$(basename "$db")")
		done

		if [ ${#databases[@]} -eq 0 ]; then
			echo "No databases found. Please create one first."
			
			continue
		fi

		databases+=("Cancel")

		PS3="Choose database to connect: "
		select db_name in "${databases[@]}"; do
		    if [ -z "$db_name" ]; then
		        echo "Invalid selection. Try again."
		        	
		        	continue
			elif [ "$db_name" == "Cancel" ]; then
				break
			elif [[ " ${databases[*]} " == *" $db_name "* ]]; then
				echo "Connecting to database '$db_name'..."
				export connected_db="$db_name"
				source ./table.sh
				break
			else
				echo "Invalid selection. Please try again."
			fi
		done
		;;
	4)
		echo "Select a database to delete:"

		# gather directories only
		shopt -s nullglob
		db_dirs=("$db_dir"/*/)
		shopt -u nullglob
		databases=()
		for db in "${db_dirs[@]}"; do
			databases+=( "$(basename "$db")" )
		done

		if [ ${#databases[@]} -eq 0 ]; then
			echo "No databases available to delete."
			
			continue
		fi

		databases+=( "Cancel" )
		PS3="Choose database: "

		select db_name in "${databases[@]}"; do
			if [ -z "$db_name" ]; then
				echo "Invalid selection."
				continue
			fi

			if [ "$db_name" = "Cancel" ]; then
				echo "Deletion cancelled."
				break
			fi

			read -r -p "Are you sure you want to delete '$db_name'? (y/n) Can't be UNDONE: " confirm
			[[ "$confirm" =~ ^[yY]$ ]] || { echo "Deletion canceled."; break; }

			DB_PATH="$db_dir/$db_name"

			if [ -d "$DB_PATH" ]; then
				if rm -rf -- "$DB_PATH"; then
					echo "Database '$db_name' deleted successfully."
				else
					echo "Failed to delete '$db_name'. Check permissions or locks."
				fi
			else
				echo "Error: Database no longer exists."
			fi
			
			break
		done
		;;
	5)
		echo "Exiting DBMS. Goodbye!"
		exit 0
		;;
	*)
		echo "Invalid choice. Please try again."
		;;
	esac

done