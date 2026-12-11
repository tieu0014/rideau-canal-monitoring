# Real-time Monitoring System for Rideau Canal Skateway
## Student Information
- **Name:** Eric Tieu
- **Student ID:** 041273376
- **Course:** CST8916 - Fall 2026

## Scenario (from project repo)
The Rideau Canal Skateway, a historic and world-renowned attraction in Ottawa, needs constant monitoring to ensure skater safety. You have been hired by the National Capital Commission (NCC) to build a real-time data streaming and visualization system.
## Architecture
![architecture](architecture/architecture-diagram.png)
## Implementation Overview
To simulate the data three python files from [rideau-canal-sensor-simulation](https://github.com/tieu0014/rideau-canal-sensor-simulation) are run each with their own connection string to output to an IoT Hub device on Azure. Each file favors safe, caution, or unsafe conditions according to the following data.
- **Safety Status Logic:**
  - **Safe:** Ice ≥ 30cm AND Surface Temp ≤ -2°C
  - **Caution:** Ice ≥ 25cm AND Surface Temp ≤ 0°C
  - **Unsafe:** All other conditions
The IoT Hub is used as an input for an Azure Stream Analytics job which queries and aggregates the data off all three devices. The stream analytics job outputs to a blob storage for archival data and to a Cosmos DB instance to connect with a dashboard.<br>

Once the data has been queried and aggregated to the Cosmos DB instance it connects to the dashboard's backend `app.py` with the Cosmos DB's URL and KEY. The front end `dashboard.js` will then request data with API requests to the backend which queries the Cosmos DB instance and serves it to the front end.

## Repository Links
- [rideau-canal-monitoring](https://github.com/tieu0014/rideau-canal-monitoring)
- [rideau-canal-sensor-simulation](https://github.com/tieu0014/rideau-canal-sensor-simulation)
- [rideau-canal-dashboard](https://github.com/tieu0014/rideau-canal-dashboard)
## Video Demonstration

- **Video Demo:** [https://youtu.be/vFYHlaLa8MA]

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
- Document ID: `{location}-{timestamp}` Set this when adding as output in step 5.
#### 4. Create Blob Storage
- Container: `historical-data`
- Path Pattern: `aggregations/{date}/{time}`. Set this when adding as output in step 5.
- Format: JSON (line separated). Set this when adding as output in step 5.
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
- Update `CONNECTION_STRING = "Your IoT Hub device connection string here"` with respective sensor connection string from Iot Hub.
- Run each with `python dl_sensor.py`, `python fa_sensor.py`, `python nac_sensor.py` in separate terminals.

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
#### IoT Hub
Using IoT Hub allows a stream of data from multiple sources to be processed asynchronously.
![iot hub device](screenshots/01-iot-hub-devices.png)
![iot hub metrics](screenshots/02-iot-hub-metrics.png)
#### Stream Analytics
Stream Analytics processes and aggregates data into a smaller package for storage or to be served.
![stream analytics query](screenshots/03-stream-analytics-query.png)
![stream analytics running](screenshots/04-stream-analytics-running.png)
#### Cosmos DB
Stores processed data that is relevant to the dashboard and can be accessed quickly.
![cosmos db data](screenshots/05-cosmos-db-data.png)
#### Blob Storage
Allows storage of archived data in sorted directories.
![blob storage files](screenshots/06-blob-storage-files.png)
#### Dashboard
Because the dashboard queries data from Cosmos DB which has data processed by Stream Analytics the HTTP requests are relevant and far smaller than if it was retrieving data from the IoT sensors directly.
![dashboard local](screenshots/07-dashboard-local.png)
![dashboard azure](screenshots/08-dashboard-azure.png)

## Challenges and Solutions
Encountered an error message which prevented writing to Cosmos DB. Created a log analytics workspace to retrieve the error message below which was only presented as `OutputDataConversionError.RequiredColumnMissing` in the stream analytics overview. Allowed me to change the stream analytics query to write to Cosmos DB.
```
{"Source":"SensorAggregations","Type":"DataError","DataErrorType":"OutputDataConversionError.RequiredColumnMissing","BriefMessage":null,"ErrorCode":"CosmosDBOutputMissingIdColumn","ErrorCategory":"DataError","Message":"The output record does not contain the document id property: [{location}-{timestamp}]. Ensure the query output contains the column [{location}-{timestamp}] with a unique non-empty string less than '255' characters.", "ExampleEvents":"[\"{\\\"location \\\" : \\\"nac_sensor\\\", \\\"{location}-{timestamp}\\\" : \\\"\\\"}\"]", "FromTimestamp":"2026-12-10T06:09:43.6963547Z","ToTimestamp":"2026-12-10T06:09:43.6963646Z","EventCount":1}
```
Used console outputs and writing to the dashboard.html through JavaScript to extract and analyze data structure.
## References
