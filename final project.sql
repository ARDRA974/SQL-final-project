create database hotel_bookings;
use hotel_bookings;
CREATE TABLE guests (
    id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(150),
    phone VARCHAR(30),
    loyalty_status VARCHAR(30)
);
CREATE TABLE rooms (
    id INT PRIMARY KEY,
    room_type VARCHAR(100),
    base_price DECIMAL(10,2),
    amenities TEXT
);
CREATE TABLE bookings (
    id INT PRIMARY KEY,
    guest_id INT,
    room_id INT,
    check_in_date VARCHAR(10),
    check_out_date VARCHAR(10),
    booking_status VARCHAR(30),

    FOREIGN KEY (guest_id)
    REFERENCES guests(id),

    FOREIGN KEY (room_id)
    REFERENCES rooms(id)
);
CREATE TABLE payments (
    id INT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10,2),
    payment_date VARCHAR(10),
    payment_status VARCHAR(30),
    FOREIGN KEY (booking_id)
    REFERENCES bookings(id)
);
CREATE TABLE seasonal_rates (
    id INT PRIMARY KEY,
    room_id INT,
    season VARCHAR(30),
    seasonal_price DECIMAL(10,2),
    discount_percentage DECIMAL(5,2),
    room_capacity INT,

    FOREIGN KEY (room_id)
    REFERENCES rooms(id)
);
select*from guests;
select count(*) from guests;
select*from rooms;
select count(*) from rooms;
select*from bookings;
select count(*) from bookings;
select*from payments;
select count(*) from payments;
select*from seasonal_rates;
select count(*)from seasonal_rates;



#data cleaning process

select count(*)as empty_emails from guests where email='';     # count empty cell from email & that replaced into null values
update guests set email=null where email='';
select count(*)as empty_phone from guests where phone='';
update guests set phone=null where phone='';
select*from guests where phone like '-%';                              # find negative value started phones
select count(*) as negative_phones from guests where phone like '-%';  # finded 178 negative values that invalid numbers then i changed null values
update guests set phone=null where phone like '-%';                    #i replaced these values with null instead of assuming or create incorrect phone numbers

select count(*)as total_rooms,sum(trim(room_type)='')as empty_roomtype,sum(trim(amenities)='')as empy_amenities from rooms; # find total rooms with empty room type count& empty_amen
update rooms set amenities=null where  trim(amenities)='';

select count(*)as total_bookings,sum(trim(check_in_date)=''),sum(trim(check_out_date)=''),sum(trim(booking_status)='') from bookings;
select booking_status,count(*) from bookings where trim(check_out_date)='' group by booking_status;  # i used group by same status to  find and count missing check out datescategorize booking based on thir booking status 
update bookings set check_out_date=null where trim(check_out_date)='';

select count(*) as  totalbookings,sum(guest_id is null),sum(room_id is null) from bookings;
select count(*)as empty_payment_dates from payments where trim(payment_date)='';
update payments set payment_date=null where trim(payment_date)='';
set sql_safe_updates=0;

select count(*)from seasonal_rates where room_id='' or season='' or seasonal_price='' or discount_percentage='' or room_capacity='';

#1. How many guests are registered in the hotel database?
-- Find the total number of registered guests
SELECT COUNT(*)FROM guests;
#Purpose: To identify the total number of registered customers.
#Business insight: This tells the hotel how many guests are registered in its database.
#I used COUNT to find the total number of guests registered in the hotel.
#This helps us understand the number of customers in the database.

#2. How many bookings are available under each booking status?
-- Count bookings based on booking status
SELECT booking_status, COUNT(*)FROM bookings GROUP BY booking_status;
# Purpose: To analyse confirmed, cancelled and other booking categories.
#Business insight: It helps identify which booking status is most common.
#I used GROUP BY and COUNT to find the number of bookings under each booking status.
#This helps identify the booking distribution.

#3. What are the total, average, highest and lowest payment amounts?
-- Calculate payment statistics
SELECT
SUM(amount),
AVG(amount),
MAX(amount),
MIN(amount),
COUNT(*)
FROM payments;
#Purpose: To understand the overall payment performance.
#Business insight: It helps the hotel understand its total payment value and average transaction size.
#I used SUM, AVG, MAX, and MIN to calculate the total, average, highest, and lowest payment amounts.
#This helps us understand the overall payment pattern.

#4. How many payments belong to each payment status?
-- Analyse payments by payment status
SELECT payment_status, COUNT(*)FROM payments GROUP BY payment_status;
#Purpose: To understand payment status distribution.
#Business insight: It helps identify how many payments are completed, pending or in other statuses.
#I used GROUP BY to count payments under each payment status.
#This helps analyse payment completion and pending payments.

#5. What is the highest payment amount in the hotel?
-- Find the highest payment amount
SELECT MAX(amount)FROM payments;
#Purpose: To identify the highest individual payment.
#Business insight: It helps identify the maximum payment transaction recorded.
#I used MAX to identify the highest payment amount.
#This helps identify the highest-value payment.

#6. Which room types receive the highest number of bookings?
-- Count bookings for each room type
SELECT rooms.room_type, COUNT(*)
FROM bookings
INNER JOIN rooms
ON bookings.room_id = rooms.id
GROUP BY rooms.room_type
ORDER BY COUNT(*) DESC;
#Purpose: To compare the popularity of different room types.
#Business insight: The hotel can identify which room types attract more bookings.
 #i joined the Bookings and Rooms tables and used GROUP BY and ORDER BY to identify which room types received the most bookings.
#This helps the hotel understand customer room preferences.

#7. How much payment amount is generated by each room type?
-- Calculate payment amount by room type
SELECT rooms.room_type, SUM(payments.amount)
FROM payments
INNER JOIN bookings
ON payments.booking_id = bookings.id
INNER JOIN rooms
ON bookings.room_id = rooms.id
GROUP BY rooms.room_type
ORDER BY SUM(payments.amount) DESC;
#Purpose: To compare payment revenue associated with each room type.
#Business insight: It helps identify which room types contribute more to recorded payment amounts.
#I joined Payments, Bookings, and Rooms tables and used SUM to calculate the payment amount generated by each room type.
#This helps compare payment contributions from different room types.

#8. Which guests have made more than one booking?
-- Identify guests with multiple bookings
SELECT guests.full_name, COUNT(bookings.id)
FROM guests
INNER JOIN bookings
ON guests.id = bookings.guest_id
GROUP BY guests.id, guests.full_name
HAVING COUNT(bookings.id) > 1;
#Purpose: To identify repeat customers.
#Business insight: The hotel can identify guests who book repeatedly and consider customer loyalty offers.
#I used JOIN, GROUP BY, and HAVING to identify guests who made more than one booking.
#This helps identify repeat customers.

#9. Which bookings do not have a matching guest record?
-- Find bookings without matching guest records
SELECT bookings.id, bookings.guest_id
FROM bookings
LEFT JOIN guests
ON bookings.guest_id = guests.id
WHERE guests.id IS NULL;
#Purpose: To check missing relationships between booking and guest records.
#Business insight: It helps identify possible data integrity issues. If no records appear, all bookings have matching guest records.
#i used LEFT JOIN to check whether any booking records had no matching guest information.
#This helps check data consistency.

#10. Display booking details along with guest names and room types.
-- Combine booking, guest and room details
SELECT
bookings.id,
guests.full_name,
rooms.room_type,
bookings.booking_status
FROM bookings
INNER JOIN guests
ON bookings.guest_id = guests.id
INNER JOIN rooms
ON bookings.room_id = rooms.id;
#Purpose: To view booking information together with customer and room details.
#Business insight: It provides a combined view of who booked and which room was booked.
#I used INNER JOIN to combine booking details with guest names and room types.
#This helps view related information from multiple tables together.

#11. Classify payments as High, Medium and Low based on payment amount.
-- Classify payments based on amount
SELECT id,amount,
CASE
    WHEN amount >= 5000 THEN 'High Payment'
    WHEN amount >= 2000 THEN 'Medium Payment'
    ELSE 'Low Payment'
END FROM payments;
#Purpose: To divide payment transactions into different value categories.
#Business insight: It helps the hotel understand the distribution of high-value and low-value transactions.
#I used CASE to classify payments into High, Medium, and Low categories based on payment amount.
#This helps understand payment categories.

#12. Which payments are higher than the average payment amount?
-- Find payments above the average amount
SELECT id, amount
FROM payments
WHERE amount > (
    SELECT AVG(amount)
    FROM payments
);
#Purpose: To identify above-average payment transactions.
#Business insight: It helps the hotel identify transactions with higher payment values compared with the overall average.
#I used a subquery with AVG to find payments that are higher than the average payment amount.
#This helps identify above-average payments.

#13. How many bookings has each guest made, including guests with zero bookings?
-- Count bookings for every guest using a CTE
WITH guest_bookings AS (
    SELECT guest_id, COUNT(*) AS booking_count
    FROM bookings
    GROUP BY guest_id
)
SELECT
guests.full_name,
COALESCE(guest_bookings.booking_count, 0)
FROM guests
LEFT JOIN guest_bookings
ON guests.id = guest_bookings.guest_id;
#Purpose: To analyse customer booking frequency, including customers who have never booked.
#Business insight: The hotel can identify inactive customers and frequent customers.


#14. Rank room types based on their number of bookings.
-- Rank room types based on booking count
SELECT
rooms.room_type,
COUNT(bookings.id) AS booking_count,
RANK() OVER (
    ORDER BY COUNT(bookings.id) DESC
) AS room_rank
FROM rooms
LEFT JOIN bookings
ON rooms.id = bookings.room_id
GROUP BY rooms.id, rooms.room_type;
#Purpose: To rank room types based on booking popularity.
#Business insight: The hotel can identify its most popular room types and those receiving fewer bookings.
#I used the RANK function to rank room types based on their number of bookings.
#This helps identify the room types with higher booking demand.

#15. Rank guests based on their total payment amount.
-- Rank guests based on total payment amount
SELECT 
    g.full_name,
    SUM(p.amount) AS total_payment
FROM guests g
JOIN bookings b ON g.id = b.guest_id
JOIN payments p ON b.id = p.booking_id
GROUP BY g.id, g.full_name
ORDER BY total_payment DESC;
#Purpose: To identify guests contributing the highest recorded payment amounts.
#Business insight: It helps the hotel identify high-value customers for customer relationship and loyalty programmes.
#I calculated the total payment amount for each guest and used RANK to rank guests based on their total payment.
#This helps identify high-value customers.


Main Business Insights
#1. Booking Analysis: Identify the most common booking statuses and understand the overall booking trends.

#2. Revenue Analysis: Analyse total and average payment amounts to understand the hotel's payment performance.

#3. Room Performance: Identify the most frequently booked room types and understand customer preferences.

#4. Customer Behaviour: Identify repeat customers and understand their booking patterns.

#5. Payment Analysis: Analyse payment statuses to identify completed, pending, or failed payments.

#6. Customer Contribution: Identify customers who contribute the highest payment amounts to the hotel.

#7. Seasonal Pricing Analysis: Compare room prices across different seasons to understand pricing patterns.
Business Recommendations
#1. Improve Room Availability: Increase the availability of popular room types based on booking demand.

#2. Customer Retention: Provide special offers and loyalty rewards to encourage repeat bookings.

#3. Payment Monitoring: Regularly monitor pending payments to improve payment collection.

#4. Pricing Strategy: Adjust seasonal room prices based on demand to improve revenue.
select bookings.id,guests.full_name from guests left join on bookings.guest_id=guests.guest_id; 