-- Run after loading the schema and seed data. Run statements individually for practice.
SELECT
  *
FROM
  channels;


SELECT
  *
FROM
  videos;


SELECT
  *
FROM
  comments;


SELECT
  v.title,
  c.handle
FROM
  videos AS v
  NATURAL INNER JOIN channels AS c
ORDER BY
  c.created_at ASC;


SELECT
  v.title AS videos,
  c.handle AS channels
FROM
  channels c
  NATURAL LEFT JOIN videos v;


SELECT
  *
FROM
  channels
WHERE
  channel_id NOT IN (
    SELECT
      channel_id
    FROM
      videos
  );


SELECT
  c.handle AS channel,
  COALESCE(v.title, 'No Video Uploaded') AS video
FROM
  channels c
  LEFT JOIN videos v ON v.channel_id = c.channel_id;


SELECT
  ch.handle,
  v.title,
  c.body
FROM
  channels ch
  LEFT JOIN videos v ON v.channel_id = ch.channel_id
  LEFT JOIN comments c ON c.video_id = v.video_id
ORDER BY
  ch.handle;


CREATE OR REPLACE VIEW comment_thread AS (
  SELECT
    co.comment_id,
    v.title AS video,
    uploader.handle AS uploader,
    COALESCE(c.handle, '(channel deleted)') AS commenter,
    co.body AS comment,
    COALESCE(parent.body, '(Direct reply to video)') AS parent_comment,
    COALESCE(parent_channel.handle, 'No Parent') AS parent_commenter
  FROM
    comments co
    LEFT JOIN channels c ON co.channel_id = c.channel_id
    JOIN videos v ON v.video_id = co.video_id
    JOIN channels uploader ON v.channel_id = uploader.channel_id
    LEFT JOIN comments parent ON co.reply_to = parent.comment_id
    LEFT JOIN channels parent_channel ON parent.channel_id = parent_channel.channel_id
  ORDER BY
    v.video_id,
    co.comment_id
);


SELECT
  *
FROM
  comment_thread
WHERE
  comment_id = 1321;


CREATE INDEX if NOT EXISTS comments_video_id_idx ON comments (video_id);


CREATE INDEX if NOT EXISTS comments_channel_id_idx ON comments (channel_id);


EXPLAIN ANALYSE
SELECT
  *
FROM
  comments
WHERE
  channel_id = 1;


EXPLAIN ANALYSE
SELECT
  *
FROM
  comments
WHERE
  comment_id = 1;
