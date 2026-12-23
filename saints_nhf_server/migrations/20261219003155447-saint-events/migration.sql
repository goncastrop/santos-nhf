BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "saint_event" (
    "id" bigserial PRIMARY KEY,
    "saintId" bigint NOT NULL,
    "kind" text NOT NULL,
    "authUserId" uuid,
    "day" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "saint_event_unique_idx" ON "saint_event" USING btree ("authUserId", "saintId", "kind", "day");
CREATE INDEX "saint_event_day_idx" ON "saint_event" USING btree ("day");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "saint_event"
    ADD CONSTRAINT "saint_event_fk_0"
    FOREIGN KEY("saintId")
    REFERENCES "saint"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR saints_nhf
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('saints_nhf', '20261219003155447-saint-events', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219003155447-saint-events', "timestamp" = now();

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
