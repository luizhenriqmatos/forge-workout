import{createClient,type SupabaseClient}from'@supabase/supabase-js';import type{State}from'./model';
const url=import.meta.env.VITE_SUPABASE_URL as string|undefined;const key=import.meta.env.VITE_SUPABASE_ANON_KEY as string|undefined;
export const supabase:SupabaseClient|null=url&&key?createClient(url,key,{auth:{persistSession:true,autoRefreshToken:true}}):null;
export const isCloudConfigured=Boolean(supabase);
// Preparacao explicita: sincronizacao somente por chamada do usuario, nunca silenciosa.
// O backup remoto e sobrescrito manualmente; updated_at nao resolve conflitos.
export async function uploadBackup(state:State){if(!supabase)throw Error('Configure VITE_SUPABASE_URL e VITE_SUPABASE_ANON_KEY');const{data:{user},error:authError}=await supabase.auth.getUser();if(authError||!user)throw Error('Faça login no Supabase antes de sincronizar');const{error}=await supabase.from('user_workout_backups').upsert({user_id:user.id,payload:state,updated_at:new Date().toISOString()},{onConflict:'user_id'});if(error)throw error}
export async function downloadBackup():Promise<State>{if(!supabase)throw Error('Supabase não configurado');const{data:{user}}=await supabase.auth.getUser();if(!user)throw Error('Faça login antes de restaurar');const{data,error}=await supabase.from('user_workout_backups').select('payload').eq('user_id',user.id).maybeSingle();if(error)throw error;if(!data)throw Error('Nenhum backup remoto encontrado');return data.payload as State}
