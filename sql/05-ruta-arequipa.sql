-- Nueva ruta Lima - Arequipa con su bus y sus salidas.
-- Es un archivo nuevo (y no un cambio en 04-datos.sql) porque el servicio migrar
-- ejecuta cada script una sola vez: los que ya figuran en dbo.Migracion no se vuelven a correr.
IF NOT EXISTS (SELECT 1 FROM dbo.Ruta WHERE Origen=N'Lima' AND Destino=N'Arequipa')
    INSERT dbo.Ruta(Origen,Destino) VALUES (N'Lima',N'Arequipa');
IF NOT EXISTS (SELECT 1 FROM dbo.Bus WHERE Placa='DEMO-03')
    INSERT dbo.Bus(Placa) VALUES ('DEMO-03');
DECLARE @ruta int=(SELECT RutaID FROM dbo.Ruta WHERE Origen=N'Lima' AND Destino=N'Arequipa');
DECLARE @bus int=(SELECT BusID FROM dbo.Bus WHERE Placa='DEMO-03');
INSERT dbo.Asiento(BusID,Numero)
SELECT @bus,n.Numero FROM (VALUES(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)) n(Numero)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Asiento a WHERE a.BusID=@bus AND a.Numero=n.Numero);
DECLARE @dia datetime2(0)=CONVERT(date,DATEADD(day,7,SYSUTCDATETIME()));
INSERT dbo.Viaje(RutaID,BusID,SalidaUTC,Tarifa)
SELECT @ruta,@bus,s.SalidaUTC,s.Tarifa
FROM (VALUES (DATEADD(hour,14,@dia),120.00),(DATEADD(hour,26,@dia),130.00)) s(SalidaUTC,Tarifa)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Viaje v WHERE v.RutaID=@ruta);
