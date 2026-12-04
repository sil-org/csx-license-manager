-- Daily owner alerts. Uses the same Vault 'cron_secret' as 35_schedule_reminder_crons.sql.
-- The function sends nothing while offboarding_settings.alerts_enabled is false.
do $$ begin perform cron.unschedule('daily-offboarding-alerts'); exception when others then null; end $$;

select cron.schedule(
  'daily-offboarding-alerts',
  '0 12 * * *', -- 12:00 UTC; set the sheet script to run a few hours earlier
  $$
  select net.http_post(
    url := 'https://lxomebvymgolbzgkxqgu.supabase.co/functions/v1/send-offboarding-alerts',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')
    ),
    body := '{}'::jsonb
  );
  $$
);
