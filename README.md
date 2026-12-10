# Real-time Monitoring System for Rideau Canal Skateway
## Student Information

## Scenario

## Architecture
![architecture](architecture/architecture-diagram.png)
## Implementation Overview

## Repository Links

## Video Demonstration

- **Video Demo:** [YouTube]

## Setup Instructions
### Azure
#### 1. Create resource group
#### 2. Create IoTHub
**(queries reference these)** <br>
Sensor Names:
- `fa_sensor`
- `dl_sensor`
- `nac_sensor`
#### 3. Create Cosmos DB
**(backend references these)**
- Database: `RideauCanalDB`
- Container: `SensorAggregations`
- Partition Key: `/location`
- Document ID: `{location}-{timestamp}`
#### 4. Create Blob Storage
- Container: `historical-data`
- Path Pattern: `aggregations/{date}/{time}`
- Format: JSON (line separated)
#### 5. Create Stream Analytics Job
inputs = IoTHub<br>
outputs = cosmos db, blob storage<br>
query = 
```
SELECT
    IoTHub.ConnectionDeviceId AS location,
    AVG("ice thickness") AS avg_ice,
    MIN("ice thickness") AS min_ice,
    MAX("ice thickness") AS max_ice,
    AVG("surface temperature") AS avg_surface,
    MIN("surface temperature") AS min_surface,
    MAX("surface temperature") AS max_surface,
    MAX("snow accumulation") AS max_snow,
    AVG("external temperature") AS avg_external,
    System.Timestamp AS timestamp,
    CONCAT(IoTHub.ConnectionDeviceId, '-', System.Timestamp) AS '{location}-{timestamp}',
    COUNT(*) AS ReadCount
INTO
    [SensorAggregations]
FROM
    [rtfinaliothub]
GROUP BY
    IoTHub.ConnectionDeviceId, TumblingWindow(second, 300)

SELECT
    IoTHub.ConnectionDeviceId AS location,
    AVG("ice thickness") AS avg_ice,
    MIN("ice thickness") AS min_ice,
    MAX("ice thickness") AS max_ice,
    AVG("surface temperature") AS avg_surface,
    MIN("surface temperature") AS min_surface,
    MAX("surface temperature") AS max_surface,
    MAX("snow accumulation") AS max_snow,
    AVG("external temperature") AS avg_external,
    System.Timestamp AS timestamp,
    COUNT(*) AS ReadCount
INTO
    [historical-data]
FROM
    [rtfinaliothub]
GROUP BY
    IoTHub.ConnectionDeviceId, TumblingWindow(second, 300)
```
### Simulators (Local)
For each .py file
- Download
- Update `CONNECTION_STRING = "Your IoT Hub device connection string here"` with each sensor connection string from Iot Hub.
- Run each with `python dl_sensor.py`, `python fa_sensor.py`, `python nac_sensor.py`

### Dashboard
#### (Option 1/2)  Local
Setup virtual environment.
```
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```
Set environment variables.
```
$env:COSMOSDB_URL = 'PASTE-YOUR-URL-HERE'
$env:COSMOSDB_KEY = 'PASTE-YOUR-KEY-HERE'
```
#### (Option 2/2)  Azure
- Create App Service
- Python 3.12
- Set environment variables `COSMOSDB_URL` `COSMOSDB_KEY`
- Deploy App from GitHub

## Results and Analysis

## Challenges and Solutions
Created a log analytics workspace to retrieve the error message below which was only presented as `OutputDataConversionError.RequiredColumnMissing` in the stream analytics overview. Allowed me to change the stream analytics query to write to Cosmos DB.
```
{"Source":"SensorAggregations","Type":"DataError","DataErrorType":"OutputDataConversionError.RequiredColumnMissing","BriefMessage":null,"ErrorCode":"CosmosDBOutputMissingIdColumn","ErrorCategory":"DataError","Message":"The output record does not contain the document id property: [{location}-{timestamp}]. Ensure the query output contains the column [{location}-{timestamp}] with a unique non-empty string less than '255' characters.", "ExampleEvents":"[\"{\\\"location \\\" : \\\"nac_sensor\\\", \\\"{location}-{timestamp}\\\" : \\\"\\\"}\"]", "FromTimestamp":"2026-12-10T06:09:43.6963547Z","ToTimestamp":"2026-12-10T06:09:43.6963646Z","EventCount":1}
```
Used console outputs and writing to the dashboard.html through javascript to see exact data structure.
## References
