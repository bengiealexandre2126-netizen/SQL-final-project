# SQL Final Project: Pet Clinic Analysis

## Project Goal
Use SQL (SQLite in DBeaver) to answer questions about a veterinary clinic's owners, pets, and procedures: who the clients are, what they bring in, and which services bring in the most money.

## Dataset and Setup
- **Source:** Pets dataset (`pets-data.db`) provided by the instructor through the course (Mountainland Technical College, Data Technology program).
- **Tools:** SQLite database opened through a DBeaver SQLite connection; all queries were written and run in DBeaver.

## Files
- `pets-data.db`: SQLite database (dataset provided in class)
- `pets_analysis.sql`: 8 documented queries
- `README.md`: this summary

## Data Structure
| Table | Rows | Key columns |
|---|---|---|
| `owners` | 89 | `OwnerID` (PK), Name, Surname, City, State |
| `pets` | 100 | `PetID` (PK), Name, Kind, Gender, Age, `OwnerID` (FK to owners) |
| `procedures_history` | 2,284 | `PetID` (FK to pets), ProcedureDate, ProcedureType, `ProcedureSubCode` |
| `procedures_details` | 41 | ProcedureType, `ProcedureSubCode`, Description, ProcedureCost |

**Relationships:** one owner has many pets, and one pet has many procedures. `procedures_history` links to `procedures_details` through `ProcedureType` + `ProcedureSubCode`. The sub code alone is not unique (for example, code 1 appears under several types), so joining on the sub code only would duplicate rows and inflate costs. All joins here use both columns.

**Data checks:** all four tables were checked for missing or blank values and for fully duplicated rows, and none were found. There are no duplicate `PetID`s, every pet has a valid owner, and every owner has at least one pet. The one integrity issue is described under "Unexpected findings".

## Queries and Insights
| # | Purpose | Concepts | Result |
|---|---|---|---|
| 1 | Pets by kind | GROUP BY, COUNT, AVG | 57 dogs, 31 cats, 12 parrots; average age is about 7 for all three |
| 2 | Owners by city | GROUP BY, LIMIT | Southfield (15) and Grand Rapids (10) lead |
| 3 | Owners with 2+ pets | INNER JOIN, HAVING | 8 owners; 3 of them have 3 pets (Lee McKenzie, Stacey Randolph, Charles Swarey) |
| 4 | Revenue by procedure type | JOIN, SUM | General surgeries earn $69,505, about 3.5x the next type |
| 5 | Pets with no history | LEFT JOIN, IS NULL | 66 pets: 39 dogs, 20 cats, 7 parrots |
| 6 | Top spending per pet | 4-table JOIN | Daniel Fay's dog Bruce is highest at $450 |
| 7 | Above-average pets | CTE, subquery | 7 of 34 pets with costs are above the $68.68 average |
| 8 | Data quality check | Subquery, NOT IN | 2,243 history rows point to PetIDs not in `pets` |

## Analysis
**Trends and patterns**
- Dogs are 57% of patients. Cats are slightly older on average (7.3 vs 6.8 years).
- Revenue is driven by surgery, not volume. Vaccinations are 63% of all procedures (1,447 of 2,284) but earn far less than the 271 general surgeries.
- Southfield has the most clients, and Michigan cities dominate the owner list.

**Unexpected findings**
- Only 34 of the 100 pets have a matching procedure record. The history table has 2,243 rows (2,227 distinct PetIDs) that do not match any pet in `pets`, so it appears to cover many more animals than the pets table does. Query 4's revenue includes those rows, while Queries 6 and 7 only cover pets in the `pets` table.
- A pet's spending is modest: the highest is $450, and the average is $68.68.

**How this answers the original questions**
SQL joins let us connect owners, pets, and procedures to see both who the clients are and where the revenue comes from. The main business takeaway is that surgeries drive income, while vaccinations and grooming drive volume. The data quality check also shows why validating joins matters before trusting totals.

## AI Usage
Claude (Anthropic) was used to help write and check the SQL queries and README.

