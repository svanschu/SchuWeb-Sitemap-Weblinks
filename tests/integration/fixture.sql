-- Test data of the Weblinks plugin (ids 9100-9119), applied by ../SchuWeb-Sitemap/dev/test.sh -p after the core
-- fixture. Each case says what it guards. XML: only categories (weblinks point to other sites);
-- HTML: categories and links. "guest: no" = not for guests, the logged-in super user sees it.

SET @now  = UTC_TIMESTAMP();
SET @comp = (SELECT extension_id FROM #__extensions WHERE type = 'component' AND element = 'com_weblinks');

-- Categories: 9100 > (9101 public, 9102 registered > 9104 public, 9103 unpublished)
SET @c = (SELECT rgt FROM #__categories WHERE id = 1);
UPDATE #__categories SET rgt = @c + 10 WHERE id = 1;
INSERT INTO #__categories
    (id, parent_id, lft, rgt, level, path, extension, title, alias, description, published, access,
     params, metadata, created_time, modified_time, language)
VALUES
    (9100, 1,    @c,     @c + 9, 1, 'sw-weblinks',                        'com_weblinks', 'SW Weblinks',            'sw-weblinks',            '', 1, 1, '{}', '{}', @now, @now, '*'),
    (9101, 9100, @c + 1, @c + 2, 2, 'sw-weblinks/sw-wl-public',           'com_weblinks', 'SW WL Public',           'sw-wl-public',           '', 1, 1, '{}', '{}', @now, @now, '*'),
    -- guest: no (registered category, also its public child 9104)
    (9102, 9100, @c + 3, @c + 6, 2, 'sw-weblinks/sw-wl-registered',       'com_weblinks', 'SW WL Registered',       'sw-wl-registered',       '', 1, 2, '{}', '{}', @now, @now, '*'),
    (9104, 9102, @c + 4, @c + 5, 3, 'sw-weblinks/sw-wl-registered/sw-wl-child', 'com_weblinks', 'SW WL Child',      'sw-wl-child',            '', 1, 1, '{}', '{}', @now, @now, '*'),
    -- nobody (unpublished category)
    (9103, 9100, @c + 7, @c + 8, 2, 'sw-weblinks/sw-wl-unpublished',      'com_weblinks', 'SW WL Unpublished',      'sw-wl-unpublished',      '', 0, 1, '{}', '{}', @now, @now, '*');

-- Weblinks (all in the public category 9101 unless stated)
INSERT INTO #__weblinks
    (id, catid, title, alias, url, description, hits, state, ordering, access, params, language, created, created_by,
     created_by_alias, modified, modified_by, metakey, metadesc, metadata, featured, xreference, publish_up,
     publish_down, version, images)
VALUES
    (9100, 9101, 'SW Link Public',      'sw-link-public',      'https://example.org/sw-public',      '', 0, 1, 1, 1, '{}', '*', @now, 0, '', @now, 0, '', '', '{}', 0, '', NULL, NULL, 1, '{}'),
    -- guest: no (registered)
    (9101, 9101, 'SW Link Registered',  'sw-link-registered',  'https://example.org/sw-registered',  '', 0, 1, 2, 2, '{}', '*', @now, 0, '', @now, 0, '', '', '{}', 0, '', NULL, NULL, 1, '{}'),
    -- nobody (unpublished)
    (9102, 9101, 'SW Link Unpublished', 'sw-link-unpublished', 'https://example.org/sw-unpublished', '', 0, 0, 3, 1, '{}', '*', @now, 0, '', @now, 0, '', '', '{}', 0, '', NULL, NULL, 1, '{}'),
    -- nobody (publish up in the future)
    (9103, 9101, 'SW Link Future',      'sw-link-future',      'https://example.org/sw-future',      '', 0, 1, 4, 1, '{}', '*', @now, 0, '', @now, 0, '', '', '{}', 0, '', '2030-01-01 00:00:00', NULL, 1, '{}'),
    -- nobody (publish down in the past)
    (9104, 9101, 'SW Link Expired',     'sw-link-expired',     'https://example.org/sw-expired',     '', 0, 1, 5, 1, '{}', '*', @now, 0, '', @now, 0, '', '', '{}', 0, '', NULL, '2020-01-01 00:00:00', 1, '{}'),
    -- guest: no (public link in a registered category)
    (9105, 9102, 'SW Link In Reg Cat',  'sw-link-in-reg-cat',  'https://example.org/sw-in-reg-cat',  '', 0, 1, 1, 1, '{}', '*', @now, 0, '', @now, 0, '', '', '{}', 0, '', NULL, NULL, 1, '{}');

-- Menu 'swtest-weblinks': one category menu item for 9100
INSERT INTO #__menu_types (id, asset_id, menutype, title, description, client_id)
VALUES (9100, 0, 'swtest-weblinks', 'SW Test Weblinks', 'SchuWeb Sitemap integration test (Weblinks plugin)', 0);

SET @m = (SELECT rgt FROM #__menu WHERE id = 1);
UPDATE #__menu SET rgt = @m + 2 WHERE id = 1;
INSERT INTO #__menu
    (id, menutype, title, alias, path, link, type, published, parent_id, level, component_id,
     browserNav, access, img, params, lft, rgt, home, language, client_id)
VALUES
    (9100, 'swtest-weblinks', 'SW Weblinks', 'sw-weblinks-menu', 'sw-weblinks-menu',
     'index.php?option=com_weblinks&view=category&id=9100', 'component', 1, 1, 1, @comp,
     0, 1, '', '{}', @m, @m + 1, 0, '*', 0);

INSERT INTO #__schuweb_sitemap
    (id, title, alias, introtext, attribs, selections, excluded_items, is_default, state, access, created)
VALUES
    (9100, 'SW Test Weblinks', 'swtest-weblinks', '',
     '{"showintro":"1","show_menutitle":"1","classname":"","columns":"","remove_duplicate":"0","remove_duplicate_menu":"0","include_link":"1","compress_xml":"0","xmlLastMod":"1","xmlInsertChangeFreq":"1","xmlInsertPriority":"1","news_publication_name":"SW Test"}',
     '{"swtest-weblinks":{"enabled":"1","order":"1","priority":"0.5","changefreq":"weekly"}}', '', 0, 1, 1, @now);

INSERT INTO #__scheduler_tasks
    (id, asset_id, title, type, execution_rules, cron_rules, state, params, priority, ordering,
     cli_exclusive, created, created_by, next_execution)
VALUES
    (9100, 0, 'SW Test Weblinks', 'schuweb.sitemap.update', '{"rule-type":"manual"}', '{"type":"manual","exp":""}', 1,
     '{"sitemap":9100,"type":["sitemap"]}', 0, 0, 0, @now, 0, NULL);
