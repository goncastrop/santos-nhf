BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "year_patron" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "year" bigint NOT NULL,
    "saintId" bigint NOT NULL,
    "receivedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "year_patron_unique_idx" ON "year_patron" USING btree ("authUserId", "year");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "year_patron"
    ADD CONSTRAINT "year_patron_fk_0"
    FOREIGN KEY("saintId")
    REFERENCES "saint"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR saints_nhf
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('saints_nhf', '20261224005455586-year-patron', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261224005455586-year-patron', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
