-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
DROP TABLE IF EXISTS recipe_quantities;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS chefs;

-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================
CREATE TABLE chefs (
  chef_id       SERIAL      PRIMARY KEY,
  name          TEXT        NOT NULL,
  hometown      TEXT        NOT NULL,
  specialty     TEXT        NOT NULL
);

CREATE TABLE ingredients (
  ingredient_id     SERIAL      PRIMARY KEY,
  name              TEXT        NOT NULL,
  unit              TEXT        NOT NULL
);

CREATE TABLE recipes (
  recipe_id     SERIAL      PRIMARY KEY,
  title         TEXT        NOT NULL,
  description   TEXT        NOT NULL,
  cook_time     INTEGER     NOT NULL,
  chef_id       INTEGER     REFERENCES chefs(chef_id) ON DELETE CASCADE
);

CREATE TABLE recipe_quantities (
  recipe_quantity_id    SERIAL        PRIMARY KEY,
  recipe_id             INTEGER       REFERENCES recipes(recipe_id) ON DELETE CASCADE,
  ingredient_id         INTEGER       REFERENCES ingredients(ingredient_id) ON DELETE CASCADE,
  quantity              INTEGER       NOT NULL,
  UNIQUE (recipe_id, ingredient_id)
);

-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================

INSERT INTO chefs (name, hometown, specialty) VALUES
  ('Sofia Reyes',       'Mexico City, Mexico',    'Mexican'),
  ('James Park',        'South Korea',            'Korean'),
  ('Lena Bauer',        'Germany',                'German'),
  ('Marcus Samuelsson', 'Germany',                'German');

INSERT INTO ingredients (name, unit) VALUES
  ('garlic',        'cloves'),
  ('pasta',         'ounces'),
  ('olive oil',     'tablespoons'),
  ('rice',          'cups'),
  ('eggs',          'whole'),
  ('soy sauce',     'tablespoons'),
  ('tomatoes',      'whole'),
  ('onion',         'whole'),
  ('chicken broth', 'cups');

INSERT INTO recipes (title, description, cook_time, chef_id) VALUES
  ('Garlic Pasta', 'A simple and flavorful pasta tossed with golden garlic, olive oil, and a hint of chili flakes.', 30, 1),
  ('Fried Rice', 'Classic fried rice stir-fried with vegetables, egg, and soy sauce for a quick satisfying meal.', 20, 2),
  ('Tomato Soup', 'A smooth and comforting soup made from ripe tomatoes, onion, and fresh herbs.', 25, 4),
  ('Jollof Rice', 'A rich and smoky West African rice dish slow-cooked in a spiced tomato and pepper sauce.', 45, 4);

INSERT INTO recipe_quantities (recipe_id, ingredient_id, quantity) VALUES
  (1,  1,  8),
  (1,  2,  4),
  (1,  3,  3),
  (2,  4,  2),
  (2,  1,  2),
  (2,  6,  2),
  (3,  1,  4),
  (3,  8,  1),
  (3,  9,  2),
  (4,  3,  4),
  (4,  1,  1),
  (4,  2,  2);

-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.
SELECT recipes.title, recipes.cook_time FROM recipes
INNER JOIN chefs ON chefs.chef_id = recipes.chef_id
WHERE chefs.name = 'Marcus Samuelsson';

-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.
SELECT ingredients.name, ingredients.unit, recipe_quantities.quantity FROM ingredients
INNER JOIN recipe_quantities ON recipe_quantities.ingredient_id = ingredients.ingredient_id
INNER JOIN recipes ON recipes.recipe_id = recipe_quantities.recipe_id
WHERE recipes.title = 'Jollof Rice';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT chefs.name, COUNT(recipes.recipe_id) AS recipe_count FROM chefs
LEFT JOIN recipes ON recipes.chef_id = chefs.chef_id
GROUP BY chefs.name
ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.
SELECT ingredients.name, COUNT(recipe_quantities.recipe_id) AS recipe_count FROM ingredients
INNER JOIN recipe_quantities ON recipe_quantities.ingredient_id = ingredients.ingredient_id
GROUP BY ingredients.name
HAVING COUNT(recipe_quantities.recipe_id) > 3;