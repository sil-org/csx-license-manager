import { supabase } from './supabase'

export async function getOffboardingTasks() {
  const { data, error } = await supabase.rpc('get_my_offboarding_tasks')
  if (error) throw error
  return data || []
}

export async function completeOffboardingTask(task, outcome) {
  const { error } = await supabase.rpc('complete_offboarding_task', { p_task_id: task.task_id, p_outcome: outcome })
  if (error) throw error
  // Same follow-up as other cancellations: drop them from the license's Google Group.
  if (outcome === 'removed') {
    supabase.functions.invoke('sync-provisioning').catch(e => console.error('provisioning sync failed:', e.message))
    supabase.functions.invoke('sync-provisioning', {
      body: { groupMembershipUpdate: { licenseId: task.license_id, email: task.user_email, action: 'remove' } },
    }).catch(e => console.error('group removal failed:', e.message))
  }
}

export async function releaseOffboardingTasks(taskIds) {
  const { error } = await supabase.rpc('release_offboarding_tasks', { p_task_ids: taskIds })
  if (error) throw error
}
