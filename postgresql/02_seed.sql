-- Seed data for channels, videos and comments. Run after 01_schema.sql in an empty practice database.
-- Safe to run on top of existing rows: handles/emails/slugs are namespaced,
-- and comment timestamps are unique per (video, channel).
-- 1) Channels -------------------------------------------------------------
INSERT INTO
  channels (handle, email)
SELECT
  'creator_' || g,
  'creator_' || g || '@example.com'
FROM
  generate_series(1, 120) AS g
ON CONFLICT (handle) DO NOTHING;


-- 2) Videos ---------------------------------------------------------------
WITH
  words AS (
    SELECT
      ARRAY[
        'sql',
        'postgres',
        'indexes',
        'joins',
        'transactions',
        'windows',
        'ctes',
        'views',
        'triggers',
        'locking',
        'vacuum',
        'replication',
        'normalized',
        'queries',
        'plans',
        'statistics',
        'upserts',
        'arrays',
        'jsonb',
        'fulltext'
      ] AS w
  )
INSERT INTO
  videos (title, description, duration_sec, slug, channel_id)
SELECT
  (
    SELECT
      w[1 + ((g * 7) % 20)]
    FROM
      words
  ) || ' explained #' || g,
  'A deep dive into ' || (
    SELECT
      w[1 + ((g * 11) % 20)]
    FROM
      words
  ) || ' — part ' || g || ' of the series.',
  -- duration between 45 seconds and 45 minutes
  45 + ((g * 37) % 2655),
  left(
    'video-' || g || '-' || (
      SELECT
        w[1 + ((g * 13) % 20)]
      FROM
        words
    ),
    50
  ),
  ch.channel_id
FROM
  generate_series(1, 450) AS g
  CROSS JOIN LATERAL (
    SELECT
      channel_id
    FROM
      channels
    ORDER BY
      channel_id
    LIMIT
      1
    OFFSET
      (g * 17) % (
        SELECT
          count(*)
        FROM
          channels
      )
  ) AS ch
ON CONFLICT (slug) DO NOTHING;


-- 3) Top-level comments ---------------------------------------------------
WITH
  bodies AS (
    SELECT
      ARRAY[
        'This finally made it click for me.',
        'Great explanation, thanks a lot!',
        'Could you cover EXPLAIN ANALYZE next?',
        'Watching this at 2x and still learning.',
        'The example at the end is gold.',
        'I was stuck on this for weeks.',
        'Bookmarking this one.',
        'Please make a follow-up on performance.',
        'Came for the syntax, stayed for the tips.',
        'This deserves way more views.'
      ] AS b
  )
INSERT INTO
  comments (channel_id, video_id, body, created_at)
SELECT
  ch.channel_id,
  v.video_id,
  (
    SELECT
      b[1 + ((g * 3) % 10)]
    FROM
      bodies
  ),
  now() - ((g * 7) || ' minutes')::interval
FROM
  generate_series(1, 1100) AS g
  CROSS JOIN LATERAL (
    SELECT
      video_id
    FROM
      videos
    ORDER BY
      video_id
    LIMIT
      1
    OFFSET
      (g * 29) % (
        SELECT
          count(*)
        FROM
          videos
      )
  ) AS v
  CROSS JOIN LATERAL (
    SELECT
      channel_id
    FROM
      channels
    ORDER BY
      channel_id
    LIMIT
      1
    OFFSET
      (g * 13) % (
        SELECT
          count(*)
        FROM
          channels
      )
  ) AS ch;


-- 4) Nested replies -------------------------------------------------------
-- Depth 1: replies to top-level comments.
-- Deeper levels reply to existing replies, inheriting the parent's video so
-- a thread never crosses videos. The recursive CTE computes each comment's
-- depth in its thread so level 2 and level 3 pick parents of depth 1 and 2.
WITH
  top AS (
    SELECT
      comment_id,
      video_id,
      count(*) OVER () AS total
    FROM
      comments
    WHERE
      reply_to IS NULL
  ),
  bodies AS (
    SELECT
      ARRAY[
        'Same here!',
        'Totally agree.',
        'Did you figure it out?',
        'This reply thread is useful too.',
        'Adding: check the docs on this.',
        'Thanks, that solved it.',
        'Any gotchas to watch out for?',
        'Well said.'
      ] AS b
  )
INSERT INTO
  comments (channel_id, video_id, reply_to, body, created_at)
SELECT
  ch.channel_id,
  t.video_id,
  t.comment_id,
  (
    SELECT
      b[1 + ((g * 5) % 8)]
    FROM
      bodies
  ),
  now() - ((10000 + g * 7) || ' minutes')::interval
FROM
  generate_series(1, 350) AS g
  CROSS JOIN LATERAL (
    SELECT
      comment_id,
      video_id
    FROM
      top
    ORDER BY
      comment_id
    LIMIT
      1
    OFFSET
      (g * 19) % (
        SELECT
          total
        FROM
          top
        LIMIT
          1
      )
  ) AS t
  CROSS JOIN LATERAL (
    SELECT
      channel_id
    FROM
      channels
    ORDER BY
      channel_id
    LIMIT
      1
    OFFSET
      (g * 23) % (
        SELECT
          count(*)
        FROM
          channels
      )
  ) AS ch;


-- Depth 2: replies to depth-1 replies.
WITH RECURSIVE
  tree AS (
    SELECT
      comment_id,
      video_id,
      reply_to,
      0 AS depth
    FROM
      comments
    WHERE
      reply_to IS NULL
    UNION ALL
    SELECT
      c.comment_id,
      c.video_id,
      c.reply_to,
      t.depth + 1
    FROM
      comments c
      JOIN tree t ON c.reply_to = t.comment_id
  ),
  lvl1 AS (
    SELECT
      comment_id AS parent_id,
      video_id
    FROM
      tree
    WHERE
      depth = 1
  ),
  bodies AS (
    SELECT
      ARRAY[
        'Same here!',
        'Totally agree.',
        'Did you figure it out?',
        'This reply thread is useful too.',
        'Adding: check the docs on this.',
        'Thanks, that solved it.',
        'Any gotchas to watch out for?',
        'Well said.',
        'Good catch, editing my comment.',
        'This should be higher.'
      ] AS b
  )
INSERT INTO
  comments (channel_id, video_id, reply_to, body, created_at)
SELECT
  ch.channel_id,
  l.video_id,
  l.parent_id,
  (
    SELECT
      b[1 + ((g * 3) % 10)]
    FROM
      bodies
  ),
  now() - ((20000 + g * 7) || ' minutes')::interval
FROM
  generate_series(1, 250) AS g
  CROSS JOIN LATERAL (
    SELECT
      parent_id,
      video_id
    FROM
      lvl1
    ORDER BY
      parent_id
    LIMIT
      1
    OFFSET
      (g * 19) % (
        SELECT
          count(*)
        FROM
          lvl1
      )
  ) AS l
  CROSS JOIN LATERAL (
    SELECT
      channel_id
    FROM
      channels
    ORDER BY
      channel_id
    LIMIT
      1
    OFFSET
      (g * 23) % (
        SELECT
          count(*)
        FROM
          channels
      )
  ) AS ch;


-- Depth 3: replies to depth-2 replies.
WITH RECURSIVE
  tree AS (
    SELECT
      comment_id,
      video_id,
      reply_to,
      0 AS depth
    FROM
      comments
    WHERE
      reply_to IS NULL
    UNION ALL
    SELECT
      c.comment_id,
      c.video_id,
      c.reply_to,
      t.depth + 1
    FROM
      comments c
      JOIN tree t ON c.reply_to = t.comment_id
  ),
  lvl2 AS (
    SELECT
      comment_id AS parent_id,
      video_id
    FROM
      tree
    WHERE
      depth = 2
  ),
  bodies AS (
    SELECT
      ARRAY[
        'Exactly what I was thinking.',
        'Confirmed, this works.',
        'Tested on Postgres 16, no issues.',
        'Adding a link in case it helps.',
        'This whole thread saved me hours.',
        'Agreed, but watch out for locks.'
      ] AS b
  )
INSERT INTO
  comments (channel_id, video_id, reply_to, body, created_at)
SELECT
  ch.channel_id,
  l.video_id,
  l.parent_id,
  (
    SELECT
      b[1 + ((g * 5) % 6)]
    FROM
      bodies
  ),
  now() - ((30000 + g * 7) || ' minutes')::interval
FROM
  generate_series(1, 80) AS g
  CROSS JOIN LATERAL (
    SELECT
      parent_id,
      video_id
    FROM
      lvl2
    ORDER BY
      parent_id
    LIMIT
      1
    OFFSET
      (g * 17) % (
        SELECT
          count(*)
        FROM
          lvl2
      )
  ) AS l
  CROSS JOIN LATERAL (
    SELECT
      channel_id
    FROM
      channels
    ORDER BY
      channel_id
    LIMIT
      1
    OFFSET
      (g * 29) % (
        SELECT
          count(*)
        FROM
          channels
      )
  ) AS ch;


-- 5) Edge cases: every sparse combination ---------------------------------
-- a) Channels with no videos and no comments.
INSERT INTO
  channels (handle, email)
SELECT
  'empty_channel_' || g,
  'empty_' || g || '@example.com'
FROM
  generate_series(1, 5) AS g
ON CONFLICT (handle) DO NOTHING;


-- b) Videos with no comments, on existing channels.
INSERT INTO
  videos (title, description, duration_sec, slug, channel_id)
SELECT
  'No-comment video #' || g,
  'Edge case: video without any comments.',
  60 + g,
  'edge-no-comments-' || g,
  ch.channel_id
FROM
  generate_series(1, 10) AS g
  CROSS JOIN LATERAL (
    SELECT
      channel_id
    FROM
      channels
    ORDER BY
      channel_id
    LIMIT
      1
    OFFSET
      (g * 37) % (
        SELECT
          count(*)
        FROM
          channels
      )
  ) AS ch
WHERE
  NOT EXISTS (
    SELECT
      1
    FROM
      videos
    WHERE
      slug = 'edge-no-comments-' || g
  );


-- c) One channel whose videos all have zero comments
--    (channel with videos, but no comments anywhere on them).
INSERT INTO
  channels (handle, email)
VALUES
  ('quiet_channel', 'quiet@example.com')
ON CONFLICT (handle) DO NOTHING;


INSERT INTO
  videos (title, description, duration_sec, slug, channel_id)
SELECT
  'Quiet video #' || g,
  'Edge case: channel with videos but zero comments.',
  120 + g,
  'edge-quiet-' || g,
  (
    SELECT
      channel_id
    FROM
      channels
    WHERE
      handle = 'quiet_channel'
  )
FROM
  generate_series(1, 3) AS g
WHERE
  NOT EXISTS (
    SELECT
      1
    FROM
      videos
    WHERE
      slug = 'edge-quiet-' || g
  );
