#!/bin/bash

if [ -z "$connected_db" ]; then
    echo "Error: No database connected. Please run db.sh first."
    exit 1
fi

DB_PATH="../databases/$connected_db"
db_dir="../databases"

DELIM="|"

# Create database directory if it doesn't exist
mkdir -p "$DB_PATH"

while true; do
    echo "=================================================="
    echo "                 DataBase Options ("$connected_db")                    "
    echo "=================================================="
    echo "1. Create Table"
    echo "2. List Databases"
    echo "3. Drop Table"
    echo "4. Insert Row"
    echo "5. Show Data"
    echo "6. Delete Row"
    echo "7. Update Cell"
    echo "8. Export to CSV (Bouns)"
    echo "9. Exit To Main Menu"
    echo "================================================"
    read -r -p "Enter Your Choice : " choice
    if [[ ! "$choice" =~ ^[1-9]$ ]]; then
        echo "plz Eneter a Valid Choice Number"
        continue
    fi
    case $choice in
        1)
            read -r -p "Enter the Table Name : " table_name
            
            # Validate empty table name
            if [[ -z "$table_name" ]]; then
                echo "Error: Table name cannot be empty."
                continue
            fi
            
            if [[ ! "$table_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
                echo "Invalid Table Name plz enter again"
                continue
            fi
            if [[ -f "$DB_PATH/$table_name.meta" || -f "$DB_PATH/$table_name.data" ]]; then
                echo "The Table allready exists"
                continue
            fi

            read -r -p "Enter the Number of Columns : " num_columns
            if [[ ! "$num_columns" =~ ^[1-9][0-9]*$ ]]; then
                echo "invalid Columns Number"
                continue
            fi

            pk_num=0
            declare -a col_names
            declare -a col_types

            for ((i=1; i<=num_columns; i++)); do
                while true; do
                    read -r -p "Enter the Name of The Column : " name_column
                    if [[ ! "$name_column" =~ ^[_a-zA-Z][a-zA-Z0-9_]*$ ]]; then
                        echo "Plz Enter a Valid Column Name "
                        continue
                    fi
                    
                    is_duplicate=0
                    for existing_name in "${col_names[@]}"; do
                        if [[ "$existing_name" == "$name_column" ]]; then
                            is_duplicate=1
                            break
                        fi
                    done

                    if [[ $is_duplicate -eq 1 ]]; then
                        echo "Error: Column name '$name_column' already exists. Choose another name."
                    else
                        break
                    fi
                done

                # Ask for data type first
                echo "1) STRING"
                echo "2) INTEGER"
                read -r -p "Enter a type for $name_column : " type_column
                while [[ ! "$type_column" =~ ^[1-2]$ ]]; do
                    read -r -p "Plz Select on of the TWO Options : " type_column
                done

                # Only ask about PK if no PK has been chosen yet
                if [[ $pk_num -eq 0 ]]; then
                    read -r -p "Should this be the PK ? (Y/n) " is_pk
                    while [[ ! "$is_pk" =~ ^[YyNn]$ ]]; do
                        read -r -p "Enter a Valid Option (Y/n) " is_pk
                    done
                    if [[ "$is_pk" =~ ^[Yy]$ ]]; then
                        case $type_column in 
                            1) col_types+=("String(PrimaryKey)") ;;
                            2) col_types+=("Integer(PrimaryKey)") ;;
                        esac
                        col_names+=("$name_column")
                        pk_num=1
                        continue
                    fi 
                fi 

                # Regular column (not PK)
                case $type_column in 
                    1) col_types+=("String") ;;
                    2) col_types+=("Integer") ;;
                esac
                col_names+=("$name_column")
            done

            # Require at least one Primary Key
            if [[ $pk_num -eq 0 ]]; then
                echo "Error: Table must have at least one Primary Key column."
                continue
            fi

            meta_file="$DB_PATH/$table_name.meta"
            data_file="$DB_PATH/$table_name.data"
            : > "$meta_file"
            : > "$data_file"

            for idx in "${!col_names[@]}"; do
                echo "${col_names[$idx]}:${col_types[$idx]}" >> "$meta_file"
            done

            header="num"
            pkstr="(PrimaryKey)"
            for col_idx in "${!col_names[@]}"; do 
                if echo "${col_types[$col_idx]}" | grep -q "$pkstr" ; then          
                    header+="$DELIM${col_names[$col_idx]}$pkstr"
                else
                    header+="$DELIM${col_names[$col_idx]}"
                fi
            done
            echo "$header" > "$data_file"
            echo "Table '$table_name' created."
            ;;
        2)
              
        if [ ! -d "$db_dir" ] || [ -z "$(ls -A "$db_dir")" ]; then
        echo "No databases found. Please create one first."
        continue
        fi

        echo "Choose an option:"
        echo "1 - View all databases"
        echo "2 - View tables in a database"
        read -r -p "Enter choice (1 or 2): " choice

        # Validate choice
        if [[ ! "$choice" =~ ^[1-2]$ ]]; then
            echo "Invalid option. Please enter 1 or 2."
            continue
        fi

        case "$choice" in
            1)
                echo "Available Databases:"
                i=1
                for db in "$db_dir"/*/; do
                [ -d "$db" ] || continue
                echo "$i - $(basename "$db")"
                ((i++))
                done
                ;;
            2)
                echo "Select a database:"
                i=1
                declare -a db_list

                for db in "$db_dir"/*/; do
                [ -d "$db" ] || continue
                echo "$i - $(basename "$db")"
                db_list[$i]="$db"
                ((i++))
                done

                # Validate database choice
                read -r -p "Enter database number: " db_choice
                
                if [[ ! "$db_choice" =~ ^[0-9]+$ ]] || [[ -z "${db_list[$db_choice]}" ]]; then
                    echo "Invalid database selection."
                    continue
                fi

                selected_db="${db_list[$db_choice]}"

                if [ -z "$selected_db" ]; then
                echo "Invalid selection."
                continue
                fi

                # Only consider .data files so we don't list .meta duplicates
                if [ -z "$(ls -A "$selected_db"/*.data 2>/dev/null)" ]; then
                echo "No tables found in this database."
                continue
                fi

                echo "Tables in $(basename "$selected_db"):"
                i=1
                for table in "$selected_db"/*.data; do
                [ -f "$table" ] || continue
                echo "$i - $(basename "$table" .data)"
                ((i++))
                done
            ;;
        *)
            echo "Invalid option."
            ;;
    esac
        ;;

        
            

        3)
       
        if [ -z "$DB_PATH" ]; then
            echo "No database selected. Please select a database first."
            continue
        fi

        # Check if database directory is empty
        if [ -z "$(ls -A "$DB_PATH" 2>/dev/null)" ]; then
            echo "No tables found in this database."
            continue
        fi

        # List tables (reset array to avoid duplicates)
        tables=()
        for table in "$DB_PATH"/*.data; do
            [ -f "$table" ] || continue
            table_name=$(basename "$table" .data)
            tables+=("$table_name")
        done

        # Check if no tables found
        if [ ${#tables[@]} -eq 0 ]; then
            echo "No Tables to drop in this Database"
            continue
        fi

        select selected_table in "${tables[@]}"; do
            if [[ -n "$selected_table" ]]; then
                break
            else
                echo "Invalid selection. Please try again."
            fi
        done

        # Confirm deletion
        read -r -p "Confirm delete '$selected_table'? (y/N): " confirm
        if [[ "$confirm" =~ ^[Yy]$ ]]; then
            rm -f -- "$DB_PATH/$selected_table.meta" "$DB_PATH/$selected_table.data"
            echo "Table '$selected_table' dropped successfully."
        else
            echo "Drop cancelled."
        fi
        ;;

       4) 
            # Check if database directory is empty
            if [ -z "$(ls -A "$DB_PATH" 2>/dev/null)" ]; then
                echo "No tables found in this database."
                continue
            fi

            # List tables (reset array to avoid duplicates)
            echo "Available Tables:"
            tables=()
            
            for table in "$DB_PATH"/*.data; do
                [ -f "$table" ] || continue
                table_name=$(basename "$table" .data)
                tables+=("$table_name")
            done

            # Check if no tables found
            if [ ${#tables[@]} -eq 0 ]; then
                echo "No tables found in this database."
                continue
            fi

            select table_name in "${tables[@]}"; do
                if [[ -n "$table_name" ]]; then
                    break
                else
                    echo "Invalid selection. Please try again."
                fi
            done
            
            meta_file="$DB_PATH/$table_name.meta" 
            data_file="$DB_PATH/$table_name.data" 
            
            last_id=$(tail -n 1 "$data_file" | cut -f 1 -d "$DELIM")
            [[ "$last_id" == "num" ]] && new_id=1 || new_id=$((last_id + 1))
            
            new_row="$new_id"
            col_pos=2  
            while IFS=':' read -r col_name col_info; do
                while true; do
                    read -r -p "Enter $col_name ($col_info): " col_val < /dev/tty
                    
                    # Sanitize input - block dangerous characters
                    if [[ "$col_val" =~ [\$\`\\\;] ]]; then
                        echo "Error: Invalid characters detected ($ \` \\ ;)"
                        continue
                    fi
                    
                    if [[ -z "$col_val" || "$col_val" == *"$DELIM"* ]];then
                        echo "Invalid Empty or Has Pipe operator"
                        continue
                    fi 

                    if [[ "$col_info" == *"Integer"* && ! "$col_val" =~ ^[0-9]+$ ]]; then
                        echo "Must be Integer." && continue
                    fi
                    if [[ "$col_info" == *"PrimaryKey"* ]]; then
						# Check PrimaryKey uniqueness
                        if ! awk -F"$DELIM" -v cv="$col_val" -v cp="$col_pos" 'NR > 1 && $cp == cv {exit 1}' "$data_file"; then
                            echo "PK exists." && continue
                        fi
                    fi
                    break
                done
                new_row+="$DELIM$col_val"
                ((col_pos++))
            done < "$meta_file"           
            echo "$new_row" >> "$data_file"
            echo "Row inserted successfully."
            ;;
        5)
            # Check if database directory is empty
            if [ -z "$(ls -A "$DB_PATH" 2>/dev/null)" ]; then
                echo "No tables found in this database."
                continue
            fi

            # List tables (reset array to avoid duplicates)
            echo "Available Tables:"
            tables=()
            
            for table in "$DB_PATH"/*.data; do
                [ -f "$table" ] || continue
                table_name=$(basename "$table" .data)
                tables+=("$table_name")
            done

            # Check if no tables found
            if [ ${#tables[@]} -eq 0 ]; then
                echo "No tables found in this database."
                continue
            fi

            select table_name in "${tables[@]}"; do
                if [[ -n "$table_name" ]]; then
                    break
                else
                    echo "Invalid selection. Please try again."
                fi
            done
            data_file="$DB_PATH/$table_name.data"
            
            echo "1) Show Whole Table"
            echo "2) Show Specific Column"
            read -r -p "Choice: " display_choice
            
            # Validate display choice
            if [[ ! "$display_choice" =~ ^[1-2]$ ]]; then
                echo "Invalid choice. Please enter 1 or 2."
                continue
            fi
            
            if [[ "$display_choice" == "1" ]]; then
                # Pretty-print the whole file
                column -t -s "$DELIM" "$data_file"
            elif [[ "$display_choice" == "2" ]]; then
                # 1. Get headers from line 1
                # 2. Replace delimiter with space to show them as a list
                header=$(head -n 1 "$data_file")
                echo "Available Columns: $header"
        
                # Count columns to set limit
                max_col=$(echo "$header" | awk -F"$DELIM" '{print NF}')
        
                read -r -p "Enter Column Number (1-$max_col): " col_num
                if [[ "$col_num" =~ ^[0-9]+$ ]] && ((col_num >= 1 && col_num <= max_col)); then
                    # Use cut to print only that column
                    cut -d "$DELIM" -f "$col_num" "$data_file" | column -t
                else
                    echo "Invalid column number."
                fi
            fi
        ;;

        6)
            # Check if database directory is empty
            if [ -z "$(ls -A "$DB_PATH" 2>/dev/null)" ]; then
                echo "No tables found in this database."
                continue
            fi

            # List tables (reset array to avoid duplicates)
            echo "Available Tables:"
            tables=()
            
            for table in "$DB_PATH"/*.data; do
                [ -f "$table" ] || continue
                table_name=$(basename "$table" .data)
                tables+=("$table_name")
            done

            # Check if no tables found
            if [ ${#tables[@]} -eq 0 ]; then
                echo "No tables found in this database."
                continue
            fi

            select table_name in "${tables[@]}"; do
                if [[ -n "$table_name" ]]; then
                    break
                else
                    echo "Invalid selection. Please try again."
                fi
            done
            data_file="$DB_PATH/$table_name.data"
            
            read -r -p "PK to delete: " pk_val
            
            # Validate empty PK
            if [[ -z "$pk_val" ]]; then
                echo "Error: PK value cannot be empty."
                continue
            fi

            # Sanitize input - block dangerous characters
            if [[ "$pk_val" =~ [\$\`\\\;] ]]; then
                echo "Error: Invalid characters detected ($ \` \\ ;)"
                continue
            fi

            if [[ "$pk_val" == *"|"* ]]; then
                echo "Error: PK cannot contain pipe (|) character."
                continue
            fi
            
            # Check if trying to delete header
            if [[ "$pk_val" == "num" ]]; then
                echo "Error: Cannot delete header row."
                continue
            fi
            
            # Use awk to delete the row safely (checking first and second columns)
            awk -F"$DELIM" -v pk="$pk_val" 'BEGIN {OFS=FS; found=0} 
                NR==1 {print $0; next} 
                ($1 == pk || $2 == pk) {found=1; next} 
                {print $0} 
                END {if (!found) exit 1}' "$data_file" > temp
            
            if [ $? -eq 0 ]; then
                mv temp "$data_file"
                echo "Row with PK '$pk_val' deleted."
            else
                rm -f temp
                echo "Error : PK '$pk_val' not Found" 
            fi 
        ;;

        7)
            # Check if database directory is empty
            if [ -z "$(ls -A "$DB_PATH" 2>/dev/null)" ]; then
                echo "No tables found in this database."
                continue
            fi

            # List tables (reset array to avoid duplicates)
            echo "Available Tables:"
            tables=()
            
            for table in "$DB_PATH"/*.data; do
                [ -f "$table" ] || continue
                table_name=$(basename "$table" .data)
                tables+=("$table_name")
            done

            # Check if no tables found
            if [ ${#tables[@]} -eq 0 ]; then
                echo "No tables found in this database."
                continue
            fi

            select table_name in "${tables[@]}"; do
                if [[ -n "$table_name" ]]; then
                    break
                else
                    echo "Invalid selection. Please try again."
                fi
            done
            data_file="$DB_PATH/$table_name.data" 
            meta_file="$DB_PATH/$table_name.meta"
            
            max_row=$(wc -l < "$data_file")
            max_col=$(head -n 1 "$data_file" | awk -F "$DELIM" '{print NF}')
            
            # Cannot update header row
            if [[ $max_row -lt 2 ]]; then
                echo "Error: No data rows to update (only header exists)."
                continue
            fi
            
            read -r -p "Row (2-$max_row): " row_num
            while [[ ! "$row_num" =~ ^[0-9]+$ ]] || ((row_num < 2 || row_num > max_row)); do 
                read -r -p "Valid row: " row_num
            done
            
            read -r -p "Col (2-$max_col): " col_num
            while [[ ! "$col_num" =~ ^[0-9]+$ ]] || ((col_num < 2 || col_num > max_col)); do 
                read -r -p "Valid col: " col_num
            done
            
            # Cannot update 'num' column
            if [[ $col_num -eq 1 ]]; then
                echo "Error: Cannot update the 'num' column (auto-generated ID)."
                continue
            fi
            
            # DataType and PK Validation for Update
            while true; do
                read -r -p "New Value: " new_val
                
                # Sanitize input - block dangerous characters
                if [[ "$new_val" =~ [\$\`\\\;] ]]; then
                    echo "Error: Invalid characters detected ($ \` \\ ;)"
                    continue
                fi

                [[ "$new_val" == *"$DELIM"* ]] && echo "No pipes." && continue
                
                # Fetch metadata for this column
                col_info=$(sed -n "$((col_num-1))p" "$meta_file")
                
             # Check DataType
            if [[ "$col_info" == *"Integer"* && ! "$new_val" =~ ^[0-9]+$ ]]; then
                echo "Error: Type must be Integer."
                continue
            elif [[ "$col_info" == *"String"* && -z "$new_val" ]]; then
            echo "Error: String cannot be empty."
                continue
            fi         
                # Check PrimaryKey uniqueness
                if [[ "$col_info" == *"PrimaryKey"* ]]; then
                    if ! awk -F"$DELIM" -v cv="$new_val" -v cp="$col_num" '$cp == cv {exit 1}' "$data_file"; then
                        echo "Error: PK exists."
                        continue
                    fi
                fi
                break
            done

            awk -v r="$row_num" -v c="$col_num" -v val="$new_val" -F"$DELIM" 'BEGIN {OFS=FS} 
                { if (NR == r) $c = val; print $0 }' "$data_file" > temp && mv temp "$data_file"
            echo "Updated."
            ;;
        8)
            read -r -p "Export Table: " table_name
            
            # Validate empty table name
            if [[ -z "$table_name" ]]; then
                echo "Error: Table name cannot be empty."
                continue
            fi

            if [[ ! "$table_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
                echo "Error: Invalid table name."
                continue
            fi
            
            if [[ -f "$DB_PATH/$table_name.data" ]]; then
                csv_file="$table_name.csv"
                
                if [[ -f "$csv_file" ]]; then
                    read -r -p "File '$csv_file' exists. Overwrite? (y/N): " confirm
                    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
                        echo "Export cancelled."
                        continue
                    fi
                fi
                
                tr "$DELIM" ',' < "$DB_PATH/$table_name.data" > "$csv_file"
                echo "Table exported to $csv_file"
            else
                echo "Table not found."
            fi
            ;;
        9) break ;;
    esac
done