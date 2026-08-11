# Cleaning Messy POS Data in PostgreSQL

## About This Project
As I prepare for my SIWES placement in the data analytics space, I realized something important: real-world data is never as clean as the datasets we get in school or on Kaggle. 

I built this project to practice handling dirty fintech data. I took a raw, messy dataset of Point of Sale (POS) agents and wrote a SQL script to clean it up so it could actually be analyzed. 

## The Problem with the Data
If I tried to run a simple `SUM()` or `AVG()` on this dataset, it would crash. Here is why:
* The `monthly_volume` column had currency symbols and commas inside it (e.g., `'₦4,500,000.50'`), making it a text string instead of a number.
* Important details were jammed into one single string (e.g., `'loc:Lagos|type:Android|kyc:verified'`).
* There were hidden duplicate rows caused by "system glitches."
* The text formatting for agent status was all over the place (e.g., `' actv '`, `'Suspended'`).

## How I Fixed It (The SQL Process)
I built a step-by-step cleaning pipeline in PostgreSQL:

1. **Played it safe:** I wrapped everything in a `START TRANSACTION` block and created a backup table. That way, if my `UPDATE` statements messed up, I wouldn't destroy the data.
2. **Removed duplicates:** I used a subquery to find exact duplicate rows and `DELETE` them while keeping the original.
3. **Cleaned the money:** I chained `REPLACE()` and `TRIM()` functions to strip out the '₦' and commas, then used `ALTER TABLE` to cast the column into a `NUMERIC` data type.
4. **Extracted data:** Instead of leaving the location trapped in a string, I used the `SPLIT_PART()` function to pull out just the state name (like 'Lagos') into its own new column.
5. **Standardized text:** I used `INITCAP` and `CASE WHEN` to clean up the agent names and statuses so everything matched.

## The Result
Once the data was actually clean and formatted correctly, I was finally able to run a query to answer a real business question: *Which region has the highest average transaction volume for active agents?*

The final script outputs a clean, aggregated table showing exactly that.
