-- GoVentes BI | Unknown dimension members
-- Run after 04_Datamart.sql and before the SSIS package.
:ON ERROR EXIT
USE [goventes_DM];
GO
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.Dim_Date WHERE DateKey = -1)
        INSERT dbo.Dim_Date (DateKey, NomMois) VALUES (-1, N'Inconnu');
    IF NOT EXISTS (SELECT 1 FROM dbo.Dim_Client WHERE ClientKey = -1)
    BEGIN
        SET IDENTITY_INSERT dbo.Dim_Client ON;
        INSERT dbo.Dim_Client (ClientKey, RETAILER_CONTACT_CODE, RETAILER_NAME) VALUES (-1, -1, N'Inconnu');
        SET IDENTITY_INSERT dbo.Dim_Client OFF;
    END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Dim_Produit WHERE ProduitKey = -1)
    BEGIN
        SET IDENTITY_INSERT dbo.Dim_Produit ON;
        INSERT dbo.Dim_Produit (ProduitKey, PRODUCT_NUMBER) VALUES (-1, -1);
        SET IDENTITY_INSERT dbo.Dim_Produit OFF;
    END;
    IF NOT EXISTS (SELECT 1 FROM dbo.Dim_Filiale WHERE FilialeKey = -1)
    BEGIN
        SET IDENTITY_INSERT dbo.Dim_Filiale ON;
        INSERT dbo.Dim_Filiale (FilialeKey, BRANCH_CODE, CITY, BranchVersionKey, IsCurrent) VALUES (-1, -1, N'Inconnu', NULL, 0);
        SET IDENTITY_INSERT dbo.Dim_Filiale OFF;
    END;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
