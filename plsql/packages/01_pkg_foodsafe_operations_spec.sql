-- Student: Nsabimana Simon Brice
-- Student ID: 27451
-- Group: Thursday Group D
-- Project: FoodSafe Inspect
-- Phase V: Package specification

CREATE OR REPLACE PACKAGE PKG_FOODSAFE_OPERATIONS AS

    PROCEDURE PR_CREATE_REINSPECTION_BATCH (
        P_DUE_DATE       IN DATE,
        P_MAX_ROWS       IN PLS_INTEGER DEFAULT 100,
        P_CREATED_COUNT  OUT PLS_INTEGER
    );

END PKG_FOODSAFE_OPERATIONS;
/
