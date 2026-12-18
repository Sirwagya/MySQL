-- Channels, videos and threaded comments. Run in a dedicated practice database.

CREATE TABLE IF NOT EXISTS channels (
    channel_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    handle text NOT NULL UNIQUE,
    email text NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS videos (
    video_id INTEGER generated always as identity PRIMARY key,
    title text NOT null,
    description text,
    duration_sec INTEGER check (duration_sec > 0),
    slug text NOT null UNIQUE check (length(slug) between 1 and 50),
    channel_id integer not null REFERENCES channels(channel_id)
            on delete cascade
);
create table if not exists comments (
    comment_id INTEGER generated always as identity PRIMARY KEY,
    channel_id INTEGER not null REFERENCES channels(channel_id)
        on delete cascade,
    video_id integer not null REFERENCES videos(video_id)
        on delete CASCADE,
    reply_to integer REFERENCES comments(comment_id)
        on delete cascade,
    body text not null,
    created_at TIMESTAMPtz not null default now(),
    UNIQUE(video_id, channel_id,created_at)
);
