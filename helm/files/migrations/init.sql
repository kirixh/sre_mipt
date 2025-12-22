CREATE SEQUENCE IF NOT EXISTS public.cities_id_seq;
CREATE SEQUENCE IF NOT EXISTS public.forecast_id_seq;

CREATE TABLE IF NOT EXISTS public.cities (
  id bigint PRIMARY KEY NOT NULL DEFAULT nextval('cities_id_seq'::regclass),
  name character varying(255)
);

ALTER SEQUENCE IF EXISTS cities_id_seq OWNED BY cities.id;

CREATE TABLE IF NOT EXISTS public.forecast (
  id bigint PRIMARY KEY NOT NULL DEFAULT nextval('forecast_id_seq'::regclass),
  "cityId" bigint,
  "dateTime" bigint,
  temperature integer,
  summary text,
  FOREIGN KEY ("cityId") REFERENCES public.cities (id)
    MATCH SIMPLE ON UPDATE NO ACTION ON DELETE CASCADE
);

ALTER SEQUENCE IF EXISTS forecast_id_seq OWNED BY forecast.id;
