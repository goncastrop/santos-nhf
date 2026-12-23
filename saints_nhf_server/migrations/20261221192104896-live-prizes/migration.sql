BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "live_game" ADD COLUMN "physicalPrizes" bigint NOT NULL DEFAULT 0;
ALTER TABLE "live_game" ADD COLUMN "physicalPrizeName" text;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "live_prize" (
    "id" bigserial PRIMARY KEY,
    "gameId" bigint NOT NULL,
    "authUserId" uuid NOT NULL,
    "rank" bigint NOT NULL,
    "prizeName" text NOT NULL,
    "code" text NOT NULL,
    "status" text NOT NULL DEFAULT 'pending'::text,
    "expiresAt" timestamp without time zone NOT NULL,
    "claimEmail" text,
    "claimedAt" timestamp without time zone,
    "deliveredAt" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "live_prize_code_idx" ON "live_prize" USING btree ("code");
CREATE INDEX "live_prize_user_idx" ON "live_prize" USING btree ("authUserId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "live_prize"
    ADD CONSTRAINT "live_prize_fk_0"
    FOREIGN KEY("gameId")
    REFERENCES "live_game"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR saints_nhf
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('saints_nhf', '20261221192104896-live-prizes', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261221192104896-live-prizes', "timestamp" = now();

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
