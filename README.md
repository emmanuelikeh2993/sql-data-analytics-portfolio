# SQL Data Analytics Portfolio

This repository contains my PostgreSQL data analysis projects, demonstrating my ability to extract, clean, and analyze data to solve real-world business problems. 

## 📂 Projects included

* **Employee HR Analytics:** Conducted exploratory data analysis on an HR dataset to identify burnout and flight risks. Implemented queries for correlation checking, calculated exact medians using continuous percentiles (`PERCENTILE_CONT`), and used advanced multi-condition filtering to profile high-risk, high-tenure employees.
* **Retail Transaction Analysis:** Explored a retail dataset to calculate gross margins, forecast return windows using date mathematics, and identify revenue percentiles using statistical aggregation functions. 

## 🛠️ Tools & Skills Demonstrated
* **Database Management:** PostgreSQL
* **Data Import/Export:** Schema creation, `COPY` commands for CSV integration, and safe data type casting.
* **Analytical Techniques:** Complex Aggregations (SUM, COUNT, MODE), Date & Interval Math, Pattern Matching (`ILIKE`), Modulo Operations, Window Functions, and division-by-zero prevention.
* **Business Logic:** Translating business requirements into strict SQL `WHERE` and `IN` filtering logic.

## 🚀 How to Run
The `.sql` files in these folders contain both the `CREATE TABLE` schemas and `COPY` commands to import the data. If you are cloning this repository, please ensure you update the absolute file paths in the `COPY` commands to match your local directory structure.
