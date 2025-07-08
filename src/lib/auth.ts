import { createClient } from '@/lib/supabase/server'
import { createServiceRoleClient } from '@/lib/supabase/service'
import { redirect } from 'next/navigation'
import type { User } from '@supabase/supabase-js'
import type { Profile } from '@/lib/database.types'

export async function getUser(): Promise<User | null> {
  try {
    const supabase = await createClient()
    const { data: { user }, error } = await supabase.auth.getUser()
    
    if (error) {
      console.error('Error getting user:', error)
      return null
    }
    
    return user
  } catch (error) {
    console.error('Auth error:', error)
    return null
  }
}

export async function getUserProfile(): Promise<Profile | null> {
  try {
    const supabase = await createClient()
    const { data: { user }, error: userError } = await supabase.auth.getUser()
    
    if (userError) {
      console.error('Error getting user:', userError)
      return null
    }
    
    if (!user) {
      console.log('No authenticated user found')
      return null
    }

    console.log('Authenticated user:', { id: user.id, email: user.email })

    // Try to get profile with regular client first
    const { data: profile, error: profileError } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', user.id)
      .single()

    if (profileError) {
      console.error('Error getting profile:', profileError)
      
      // If table doesn't exist, return null and let the user know
      if (profileError.code === '42P01') {
        console.error('Profiles table does not exist. Please run the database setup script.')
        return null
      }
      
      // If profile doesn't exist, create one using service role
      if (profileError.code === 'PGRST116') {
        console.log('Profile not found, creating new profile...')
        
        try {
          const serviceSupabase = createServiceRoleClient()
          const { data: newProfile, error: createError } = await serviceSupabase
            .from('profiles')
            .insert({
              id: user.id,
              email: user.email!,
              role: 'client'
            })
            .select()
            .single()
          
          if (createError) {
            console.error('Error creating profile:', createError)
            return null
          }
          
          console.log('New profile created:', newProfile)
          return newProfile
        } catch (createError) {
          console.error('Service role error:', createError)
          return null
        }
      }
      
      return null
    }

    console.log('Profile found:', profile)
    return profile
  } catch (error) {
    console.error('Unexpected error in getUserProfile:', error)
    return null
  }
}

export async function requireAuth(): Promise<User> {
  const user = await getUser()
  if (!user) {
    redirect('/login')
  }
  return user
}

export async function requireAdmin(): Promise<Profile> {
  const profile = await getUserProfile()
  if (!profile || profile.role !== 'admin') {
    redirect('/dashboard')
  }
  return profile
}

export async function signOut() {
  const supabase = await createClient()
  await supabase.auth.signOut()
  redirect('/login')
}

export function isValidEmail(email: string): boolean {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
  return emailRegex.test(email)
}

export function isValidPassword(password: string): boolean {
  // At least 8 characters, 1 uppercase, 1 lowercase, 1 number
  const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$/
  return passwordRegex.test(password)
}
