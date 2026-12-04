// Apps Script for the "Workday Recently Unaffiliated Report" sheet. Sends only
// the five fields License Manager needs: no names, no reasons for leaving.
//
// Script properties (Project Settings):
//   FEED_URL     https://<project>.supabase.co/functions/v1/ingest-departures
//   FEED_SECRET  same value as the OFFBOARDING_FEED_SECRET Edge Function secret
// Add a daily time trigger on sendDepartures, after the report refreshes.

function sendDepartures() {
  const props = PropertiesService.getScriptProperties();
  const values = SpreadsheetApp.getActive().getSheetByName('recent2').getDataRange().getDisplayValues();
  const header = values.shift();
  const col = name => {
    const i = header.indexOf(name);
    if (i < 0) throw new Error('Missing column: ' + name);
    return i;
  };
  const columns = {
    staff_id: col('Staff ID'),
    sil_email: col('SIL Email ID'),
    work_email: col('Primary Work Email'),
    end_date: col('SIL Affiliation End Date'),
    action_code: col('Action to Take'),
  };
  const rows = values
    .map(r => Object.fromEntries(Object.entries(columns).map(([k, i]) => [k, r[i].trim()])))
    .filter(r => r.staff_id && r.end_date);
  if (rows.length < 1000) throw new Error('Report looks incomplete: ' + rows.length + ' rows');
  if (rows.some(r => r.action_code === '#N/A')) console.warn('Report has #N/A action codes; those rows are ignored.');

  const res = UrlFetchApp.fetch(props.getProperty('FEED_URL'), {
    method: 'post',
    contentType: 'application/json',
    headers: { Authorization: 'Bearer ' + props.getProperty('FEED_SECRET') },
    payload: JSON.stringify({ rows }),
    muteHttpExceptions: true,
  });
  console.log(res.getContentText());
  if (res.getResponseCode() !== 200) throw new Error('Feed failed: ' + res.getResponseCode());
}
