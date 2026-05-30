import os
import csv
import json

csv_path = os.path.join(os.path.dirname(__file__), "sample_data.csv")
json_path = os.path.join(os.path.dirname(__file__), "sample_data.json")

print("CSV file path:", csv_path)
print("------------- Just check the CSV Data -------------")
with open(csv_path, newline="", encoding="utf-8") as csv_file:
    reader = csv.DictReader(csv_file)

    print("CSV Headers:")
    print(reader.fieldnames)

    print("CSV Rows as dictionaries:")
    for row in reader:
        print(row)


print("------------- Prepare to work with PyMySQL library -------------")

with open(csv_path, newline="", encoding="utf-8") as csv_file:
    reader = csv.DictReader(csv_file)
    rows = []
    for row in reader:
        # print("Dictionary row:", row)
        tupple_row = (row["name"], row["email"], row["city"])
        # print("Tuple row:", tupple_row)
        rows.append(tupple_row)

print("All tuple rows:")
print(rows)

print("------------- Just check the JSON Data -------------")
with open(json_path, "r", encoding="utf-8") as json_file:
    data = json.load(json_file)

print("Raw Python data:")
print(data)
print()

print("Each item as a dictionary")
for item in data:
    print(item)

print("Prepare JSON DATA for insert into the DATABASE with PyMSQL")
data_pymsql = [
    (row["name"], row["email"], row["city"])
     for row in data
]

print(data_pymsql)

