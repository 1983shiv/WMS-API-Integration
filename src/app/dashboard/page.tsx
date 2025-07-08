import { redirect } from 'next/navigation'
import { requireAuth, getUserProfile } from '@/lib/auth'
import DashboardClient from './DashboardClient'

export default async function DashboardPage() {
  console.log('🔍 Dashboard: Starting authentication check...')
  
  const user = await requireAuth()
  console.log('✅ Dashboard: User authenticated:', { id: user.id, email: user.email })
  
  const profile = await getUserProfile()
  console.log('📊 Dashboard: Profile result:', { profile })

  if (!profile) {
    console.log('❌ Dashboard: No profile found, redirecting to login...')
    redirect('/login')
  }

  console.log('✅ Dashboard: Profile found, rendering dashboard...')
  return <DashboardClient profile={profile} />
}
