create table if not exists quota_stamps (
  id bigserial primary key,
  bucket text not null,
  subject text not null,
  at_ms bigint not null,
  cost integer not null check (cost > 0 and cost <= 10000)
);

create index if not exists quota_stamps_bucket_at on quota_stamps (bucket, at_ms);
