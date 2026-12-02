-- SENTENCIAS DE LOS EJERCICIOS EN PostgreSQL(queries):


 

-- 1. Escribe una consulta que recupere los Vuelos (flights) y su identificador que figuren con status On Time.

-- Consulta: selcciono la columna del identificador de los vuelos(flight_id - clave primaria) de la tabla "flights", donde la condición es: "que figuren con status On Time." He añadido la columna "flight_no" al SELECT para que se entienda mejor o sea más visual la tabla resultante.

SELECT flight_id, flight_no
FROM  flights
WHERE status = 'On Time';

-- SINTAXIS:   SELECT columnas
--             FROM tabla
--             WHERE condición;



-- 2. Escribe una consulta que extraiga todas las columnas de la tabla bookings y refleje todas las reservas que han supuesto una cantidad total mayor a 1.000.000 (Unidades monetarias).
-- Nota: las tablas son públicas de Rusia, por tanto son Rublos sus unidades monetarias

-- Consulta: el asterisco "*" seleciona todas las columnas. "todas las reservas que han supuesto una cantidad total mayor a 1.000.000" = total_amount > 1.000.000

SELECT *
FROM  bookings
WHERE total_amount > 1000000;



-- 3. Escribe una consulta que extraiga todas las columnas de los datos de los modelos de aviones disponibles (aircraft_data). Puede que os aparezca en alguna actualización como "aircrafts_data", revisad las tablas y elegid la que corresponda.

SELECT *
FROM aircrafts_data;



-- 4. Con el resultado anterior visualizado previamente, escribe una consulta que extraiga los identificadores de vuelo que han volado con un Boeing 737. (Código Modelo Avión = 733)

-- VERSIÓN A)
-- Consulta: "identificadores de vuelo" = "flight_id". Condición para las tuplas de la nueva tabla: "han volado con un Boeing 737" = "  model = 'Boeing 737'  ". Como en el SELECT y en la condición WHERE estoy utilizando atributos/ columnas de tablas diferentes, uno ambas tablas mediante un JOIN. Nota: cómo se conectan ambas tablas a través de su clave común: "ON flights.aircraft_code = aircrafts_data.aircraft_code"

SELECT flights.flight_id

FROM  flights JOIN aircrafts_data 
  ON flights.aircraft_code = aircrafts_data.aircraft_code

WHERE aircrafts_data.model = 'Boeing 737-300';
-- En la base de datos de demostración, el modelo no es exactamente 'Boeing 737', sino 'Boeing 737-300'.

-- VERSIÓN B)
-- Consulta: utilizo el dato "Código Modelo Avión = 733" para la columna aircraft_code de la tabla flights. De manera que no me hace falta hacer un JOIN para unir ambas tablas.

SELECT flight_id
FROM  flights 
WHERE aircraft_code = '733';



-- 5. Escribe una consulta que te muestre la información detallada de los tickets que han comprado las personas que se llaman Irina.

-- Consulta: "muestre la información detallada" = Selecciono todas las columnas mediante: "*".
-- "de los tickets" = tabla tickets. Condición WHERE: "que han comprado las personas que se llaman Irina." = "  passenger_name = 'Irina'  "

SELECT *
FROM  tickets
WHERE passenger_name ILIKE 'Irina%';
-- Acaraciones:

-- Al trabajar con la base de datos de esta aerolínea (demo): 
--    1. NOMBRE Y APELIDOS VAN JUNTOS. En la columna "passenger_name", los nombres suelen registrarse 
        --  completos(ejemplo: 'IRINA IVANOVA' o 'IRINA PETROVA'), no solo la palabra 'Irina'.
--    2. MAYÚSCULAS. En este dataset ruso traducido al inglés, los nombres aparecen guardados en    
        --  mayúsculas('IRINA...').
-- SOLUCIONES:        
-- " LIKE " = Para buscar a cualquier persona que se llame Irina(independientemente de su apellido)
-- " ILIKE " = Ignora mayúsculas y minúsculas
-- " % " =  Significa "cualquier texto que venga después". Por ejemplo, capturará tanto 'IRINA IVANOVA' como 'IRINA PETROVA', etc.



-- A partir de aquí son queries opcionales para continuar practicando:


-- 6. Mostrar las ciudades con más de un aeropuerto.

-- Consulta:

SELECT city, COUNT(airport_code) AS numero_aeropuertos
FROM airports_data GROUP BY city
HAVING COUNT(airport_code) > 1;

-- "SELECT city, COUNT(airport_code) AS numero_aeropuertos" = Muestra el nombre de la ciudad y el número de aeropuerto asignados a ella. La columna referente a este conteo se llamará "numero_aeropuertos".

-- "FROM airports_data GROUP BY city" = "FROM airports_data" hace referencia a la tabla de origen,mientras que "GROUP BY city" junta todos los aeropuertos que pertenecen a la misma ciudad.

-- "HAVING COUNT(airport_code) > 1" = Condición(WHERE). Filtra los grupos resultantes para quedarse solo con las ciudades que tienen más de 1 aeropuerto.

-- Observaciones: "WHERE"(condición) actúa filtrando filas individuales antes de que SQL realice cualquier cálculo o conteo. Por esa razón, SQL prohíbe rotundamente usar funciones de agrupación como "COUNT()" dentro de un "WHERE" ("ERROR: aggregate functions are not allowed in WHERE").



-- 7. Mostrar el número de vuelos por modelo de avión.

-- número de vuelos = COUNT(flight_id)
-- por modelo de avión = GROU BY aircraft_code

-- Consulta: mediante el SELECT, muestro 2 columnas; una con el modelo de avión(aircraft_code) y otra con el número de vuelos. Obtengo los datos de la tabla vuelos(FROM flights) agrupados por el modelo de avión(aircraft_code)
SELECT aircraft_code AS modelo_de_avion, COUNT(flight_id) AS numero_vuelos
FROM flights GROUP BY aircraft_code;



-- 8. Reservas con más de un billete (varios pasajeros).

-- Consulta: 

SELECT book_ref AS reserva, COUNT(ticket_no) AS cantidad_de_billetes

FROM tickets
  GROUP BY book_ref

HAVING COUNT(ticket_no) > 1;

-- "SELECT book_ref AS reserva, COUNT(ticket_no) AS cantidad_de_billetes" = Muestro dos columnas en la tabla resultante; una con el identificador de cada reserva(book_ref) y otra con la cantidad de billetes/pasajeros por cada reserva.

-- "GROUP BY book_ref" = Agrupo los tickets en base a las reservas(book_ref), para luego contar la cantidad de billetes "COUNT(ticket_no)" por cada reserva.

-- "HAVING COUNT(ticket_no) > 1" = Condición. Filtra las reservas que tienen más de 1 billete.

-- Notas: "ticket_no" representa el número único de billete o pasaje.



-- 9. Vuelos con retraso de salida superior a una hora.

-- SELECT identificación del vuelo(flight_id, flight_no) 
-- y el cálculo visual de la duración del retraso(retraso_de_salida).
SELECT flight_id, flight_no, actual_departure - scheduled_departure AS retraso_de_salida
FROM flights
WHERE actual_departure - scheduled_departure > INTERVAL '1 hour';
--                                       ... o INTERVAL '1 HOUR'

-- Aclaraciones:

-- Diferencia de tiempos: Restar dos timestamps ("actual_departure - scheduled_departure") genera un resultado de tipo "interval".

-- Uso de INTERVAL: Es la forma estándar en PostgreSQL para comparar horas, minutos o días (ejemplos: `INTERVAL '30 minutes'`, `INTERVAL '1 hour'`, `INTERVAL '1 day'`).
--  En SQL y PostgreSQL no se puede escribir "1h" de forma directa. Para definir lapsos de tiempo se utiliza la palabra clave "INTERVAL" acompañada del tiempo entre comillas simples.