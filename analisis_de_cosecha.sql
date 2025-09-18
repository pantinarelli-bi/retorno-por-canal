DECLARE @MesBase CHAR(6) = '202501';
DECLARE @FechaBase DATE = CONVERT(date, LEFT(@MesBase,4) + '-' + RIGHT(@MesBase,2) + '-01');

WITH Poblacion AS (
    SELECT
        CRE.IdCredito,
        CRE.IdCliente,
        PIV.DeciPerfilRiesgoCombinado AS PRC,
        CRE.usuario_alta,
        PIV.DeciPerfilDelSolicitante
    FROM sappCREDISHOPP_STRESS..sappCREDITOS CRE
    INNER JOIN ORIGINACION..ETLLoanRequest ETL
        ON ETL.sappCreditId = CRE.IdCredito
    LEFT JOIN ORIGINACION..PivotETLDecisionEngineResult PIV
        ON PIV.ETLLoanRequest_id = ETL.Id
    WHERE CRE.IdProducto = 19
),
Incentivos AS (
    SELECT
        mov.idcredito,
        mov.f_alta as periodo,
        tp.origenTipoProducto,
        l.Porc_Descuento_Cuota,
        l.Tope_Descuento,
        mov.total
    FROM sappCREDISHOPP_STRESS..sappMOV_NCND mov (NOLOCK)
    INNER JOIN sappCREDISHOPP_STRESS..sappCREDITOS cre (NOLOCK)
        ON cre.IdCredito = mov.IdCredito
    INNER JOIN sappCREDISHOPP_STRESS..sappTIPO_PRODUCTO tp
        ON tp.Id = cre.IdProducto
    INNER JOIN sappCREDISHOPP_STRESS..sappLineas l
        ON l.idLinea = cre.idLinea
    WHERE mov.concepto LIKE '%PROMO LINEA%'
      AND mov.f_baja IS NULL
      AND mov.F_alta >= '20240101'
      AND cre.solicitud IN ('ACT','CAN')
      AND mov.Cuota = 1
)
SELECT
    CONVERT(varchar(7),MIN(mov.f_alta),120) f_alta,
    cre.IdCliente,
    MIN(cre.idcredito) idcredito,
        CASE WHEN INC.idcredito IS NOT NULL 
         THEN 'Con Incentivo' 
         ELSE 'Sin Incentivo' 
    END AS TienePromoLinea,
    CASE WHEN COALESCE(pob.DeciPerfilDelSolicitante,'ClienteNuevo') = 'ClienteNuevo'
         THEN 'Nuevo' ELSE 'Conocido' END AS Perfil,
    pob.usuario_alta AS usuario_alta,
    pob.PRC AS PRC,
    CONVERT(int,MIN(cre.capital_solicitado)) capital_solicitado,
    MIN(INC.Porc_Descuento_Cuota) porcentaje_descuento_cuota,
    MIN(INC.Tope_Descuento) tope_descuento,
    CONVERT(int,MIN(INC.total)) total_incentivo,
    MIN(cre.tasa) tasa,
    MIN(cre.cuotas) plazo,
    CONVERT(int,MIN(cre.total_cuota)) total_cuota,
    CONVERT(int,SUM(cob.M1)) M1,
    CONVERT(int,SUM(cob.M2)) M2,
    CONVERT(int,SUM(cob.M3)) M3,
    CONVERT(int,SUM(cob.M4)) M4,
    CONVERT(int,SUM(cob.M5)) M5,
    CONVERT(int,SUM(cob.M6)) M6,
    CONVERT(int,SUM(cob.M7)) M7,
    CONVERT(int,SUM(cob.M8)) M8,
    CONVERT(int,SUM(cob.M9)) M9,
    CONVERT(int,SUM(cob.M10)) M10,
    CONVERT(int,SUM(cob.M11)) M11,
    CONVERT(int,SUM(cob.M12)) M12,
    CONVERT(int,SUM(cob.M13)) M13,
    CONVERT(int,SUM(cob.M14)) M14
FROM sappCREDISHOPP_STRESS..sappMOV_NCND mov (NOLOCK)
INNER JOIN sappCREDISHOPP_STRESS..sappCREDITOS cre (NOLOCK)
    ON cre.IdCredito = mov.IdCredito
LEFT JOIN Poblacion pob
    ON pob.IdCredito = cre.IdCredito
INNER JOIN sappCREDISHOPP_STRESS..sappTIPO_PRODUCTO tp
    ON tp.Id = cre.IdProducto
LEFT JOIN (
    SELECT
        idcredito,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > @FechaBase
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 1, @FechaBase)
                THEN importe ELSE 0 END) AS M1,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 1, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 2, @FechaBase)
                THEN importe ELSE 0 END) AS M2,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 2, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 3, @FechaBase)
                THEN importe ELSE 0 END) AS M3,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 3, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 4, @FechaBase)
                THEN importe ELSE 0 END) AS M4,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 4, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 5, @FechaBase)
                THEN importe ELSE 0 END) AS M5,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 5, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 6, @FechaBase)
                THEN importe ELSE 0 END) AS M6,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 6, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 7, @FechaBase)
                THEN importe ELSE 0 END) AS M7,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 7, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 8, @FechaBase)
                THEN importe ELSE 0 END) AS M8,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 8, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 9, @FechaBase)
                THEN importe ELSE 0 END) AS M9,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 9, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 10, @FechaBase)
                THEN importe ELSE 0 END) AS M10,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 10, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 11, @FechaBase)
                THEN importe ELSE 0 END) AS M11,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 11, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 12, @FechaBase)
                THEN importe ELSE 0 END) AS M12,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 12, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 13, @FechaBase)
                THEN importe ELSE 0 END) AS M13,
        SUM(CASE WHEN TRY_CONVERT(date, fechaCancelacion, 103) > DATEADD(MONTH, 13, @FechaBase)
                 AND TRY_CONVERT(date, fechaCancelacion, 103) <= DATEADD(MONTH, 14, @FechaBase)
                THEN importe ELSE 0 END) AS M14
    FROM sappCredishoppBI..REPORTE_COBRANZA
    GROUP BY idcredito
) cob ON cob.idcredito = mov.IdCredito
LEFT JOIN Incentivos INC
    ON INC.idcredito = CRE.IdCredito
WHERE 
mov.f_baja IS NULL
    AND mov.f_alta >= @FechaBase
    AND mov.f_alta < DATEADD(MONTH, 1, @FechaBase)
AND cre.solicitud IN ('ACT','CAN','LIQ')
AND mov.Cuota = 1
AND cre.IDproducto = 19
GROUP BY
    cre.IdCliente,
    pob.usuario_alta,
    pob.PRC,
    pob.DeciPerfilDelSolicitante,
    CASE WHEN INC.idcredito IS NOT NULL 
         THEN 'Con Incentivo' ELSE 'Sin Incentivo' END;