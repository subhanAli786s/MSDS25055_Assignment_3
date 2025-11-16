# 1. Install and load packages
install.packages("RMariaDB")
install.packages("ggplot2")
library(DBI)
library(RMariaDB)
library(data.table)   # optional, for analysis
library(ggplot2)

# 2. Connect to your MySQL Workbench database
con <- dbConnect(
  drv      = MariaDB(),
  host     = "localhost",     # same as Workbench
  port     = 3306,
  user     = "root",          # or your MySQL username
  password = "subhan786", # enter your MySQL password here
  dbname   = "sakila"         # replace with your schema/database name
)

# 3. List all available tables
dbListTables(con)

# 4. Read the 'film' table into R
films <- dbGetQuery(con, "SELECT * FROM film;")
languages <- dbGetQuery(con, "SELECT * FROM language;")
customers <- dbGetQuery(con, "SELECT * FROM customer;")
payments <- dbGetQuery(con, "SELECT * FROM payment;")
staffs <- dbGetQuery(con, "SELECT * FROM staff;")
inventorys <- dbGetQuery(con, "SELECT * FROM inventory;")
rentals <- dbGetQuery(con, "SELECT * FROM rental;")
# 5. Convert to data.table (recommended for data analysis)
setDT(films)
setDT(languages)
setDT(customers)
setDT(payments)
setDT(staffs)
setDT(inventorys)
setDT(rentals)
# 6.query to display all films that have a rating of PG and a rental duration greater than 5 days
result1 <- films[rating == "PG" & rental_duration > 5, 
                 .(film_id, title, rating, rental_duration)]
print(result1)

# 7. Write a query to display the average rental rate of films, grouped by their rating.  
result2 <- films[, .(avg_rental_rate = mean(rental_rate)), by = rating]
print(result2)

#8. Write a query to count the total number of films in each language.

result3 <- merge(films, languages, 
                 by = "language_id")[,
                                     .(total_films = .N), 
                                     by = name]
print(result3)


#9. List the customers’ names and the store they belong to. 
result4 <- customers[, .(
  customer_id,
  customer_name = paste(first_name, last_name),
  store_id
)]

print(result4)



#10  Display the payment amount, payment date, and the staff member who processed each payment. 
result5 <- merge(payments, staffs, 
                 by = "staff_id")[,
                                  .(
                                    payment_id,
                                    amount,
                                    payment_date,
                                    staff_name = paste(first_name, last_name)
                                  )]

print(result5)



#11.  Find the films that are not rented.   
rented_data <- merge(inventorys, rentals, 
                     by = "inventory_id", 
                     all.x = TRUE)

result6 <- films[!film_id %in% rented_data[!is.na(rental_id)]$film_id,
                .(film_id, title)]

print(result6)





#12 Plot any graph of your choice. 
rating_summary <- films[, .(total_films = .N), by = rating]

# Plot
ggplot(rating_summary, aes(x = rating, y = total_films)) +
  geom_bar(stat = "identity", fill = "skyblue") +
  labs(
    title = "Number of Films by Rating",
    x = "Rating",
    y = "Total Films"
  ) +
  theme_minimal()



# 12. Close the connection when done
dbDisconnect(con)