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
