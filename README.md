# Migracion-de-base-de-datos

Repositorio de archivos complementarios para la migración de la base de datos `inventario_legacy` desde **MariaDB** hacia **Microsoft SQL Server** y **Oracle Database**.

## Contenido

- `inventario_legacy_sqlserver.sql`: Script completo migrado a **Microsoft SQL Server (T-SQL)** con las 6 tablas, 75 registros, restricciones, índices, columna calculada `PERSISTED`, vista `vista_inventario`, procedimiento almacenado `consultar_ventas_cliente` y triggers basados en conjuntos (`inserted`/`deleted`).
- `inventario_legacy_oracle.sql`: Script completo migrado a **Oracle Database (PL/SQL)** con las 6 tablas, 75 registros, restricciones, índices, columna calculada `VIRTUAL`, vista `vista_inventario`, procedimiento almacenado `consultar_ventas_cliente` (`SYS_REFCURSOR`) y triggers `FOR EACH ROW`.
- *(Pendiente de agregar tras ejecutar en los motores)*:
  - `erd_sqlserver.png`: Diagrama Entidad-Relación generado desde SQL Server Management Studio (SSMS).
  - `erd_oracle.png`: Diagrama Entidad-Relación generado desde Oracle SQL Developer Data Modeler.
