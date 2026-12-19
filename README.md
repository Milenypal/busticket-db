# BusTicket – Base de datos
SQL Server 2022. Ocho tablas del negocio: Ruta, Bus, Asiento, Viaje, Pasajero, Reserva, Pago y Comprobante. El diagrama entidad-relación (columnas, PK, FK, restricciones únicas e índice filtrado) se encuentra en `diagrama.svg` y `diagrama.png`.

## Ejecutar junto al backend
Mantenga las carpetas `busticket-db` y `busticket-api` en el mismo directorio. Siga el README de la API. El servicio de migración aplica los cuatro archivos en orden, registra sus nombres y omite los ya aplicados. La tabla técnica Migracion pertenece al instalador.

## Ejecutar el esquema por separado en SSMS
Cree una base vacía para las pruebas, selecciónela en SSMS y ejecute por orden:
1. `sql/01-tablas.sql`: tablas, claves foráneas compuestas y restricciones.
2. `sql/02-indices.sql`: unicidad de la ocupación y búsqueda.
3. `sql/03-procedimientos.sql`: reserva y pago con transacciones.
4. `sql/04-datos.sql`: dos rutas, dos buses de 12 asientos y tres salidas una semana después de la instalación.
5. `sql/05-ruta-arequipa.sql`: ruta Lima - Arequipa con un bus de 12 asientos y dos salidas. Los cambios de datos van en un archivo nuevo, porque `migrar` no vuelve a ejecutar un script que ya aplicó.

En una base de demostración recién creada, `pruebas/reglas.sql` verifica la repetición de solicitudes, el conflicto de asiento, la unicidad del comprobante y otra salida del mismo bus. El script genera operaciones ficticias. GitHub Actions lo ejecuta en una instancia nueva y temporal. Use la instalación por migraciones o la manual en bases distintas.

## Regla de venta
Una reserva está RESERVADA, VENDIDA o CANCELADA. La cancelación libera la plaza y conserva su historia. Las reservas se mantienen hasta cancelación o venta. Los viajes pasados quedan fuera de la búsqueda y de nuevas ventas. Un pago corresponde a una sola reserva. Los importes se expresan en soles (PEN).

## Operador y autenticación con Keycloak
La columna `Operador` de `Pasajero` y `Reserva` guarda el identificador (`sub`) del token JWT que valida la API. Desde la versión con login, cada taquillero (`taquilla1`, `taquilla2`) inicia sesión en la pantalla de Keycloak y el backend registra sus operaciones con su propio `sub`; el cliente de servicio `taquilla-demo` (request.http) usa el `sub` de su cuenta de servicio. Por eso cada taquilla solo ve y modifica sus pasajeros y reservas: las consultas y `sp_RegistrarReserva` / `sp_RegistrarPago` filtran siempre por `@Operador`, y las claves foráneas compuestas `(PasajeroID, Operador)` impiden reservar con un pasajero de otra taquilla. El esquema no guarda contraseñas ni tokens: la identidad vive en Keycloak y la sesión del panel en Redis.
