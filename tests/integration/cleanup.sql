-- Removes the test data of fixture.sql (ids 9100-9119). The core cleanup.sql shrinks the nested set roots.
DELETE FROM #__scheduler_tasks WHERE id BETWEEN 9100 AND 9119;
DELETE FROM #__schuweb_sitemap WHERE id BETWEEN 9100 AND 9119;
DELETE FROM #__menu WHERE id BETWEEN 9100 AND 9119;
DELETE FROM #__menu_types WHERE id BETWEEN 9100 AND 9119;
DELETE FROM #__weblinks WHERE id BETWEEN 9100 AND 9119;
DELETE FROM #__categories WHERE id BETWEEN 9100 AND 9119;
