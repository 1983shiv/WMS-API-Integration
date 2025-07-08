import { createClient } from '@/lib/supabase/server'
import { NextResponse } from 'next/server'

export async function GET() {
  try {
    const supabase = await createClient()
    
    // Test database connection
    console.log('🔍 Testing database connection...')
    
    // First, check if we can connect to the database at all
    const { data: connectionTest, error: connectionError } = await supabase
      .from('information_schema.tables')
      .select('table_name')
      .eq('table_schema', 'public')
      .eq('table_name', 'profiles')
      .limit(1)
    
    if (connectionError) {
      console.error('❌ Database connection error:', connectionError)
      return NextResponse.json({
        success: false,
        error: 'Database connection error',
        details: connectionError,
        message: 'Cannot connect to database or check table existence'
      }, { status: 500 })
    }
    
    // Check if profiles table exists
    const profilesTableExists = connectionTest && connectionTest.length > 0
    
    if (!profilesTableExists) {
      console.error('❌ Profiles table does not exist')
      return NextResponse.json({
        success: false,
        error: 'Profiles table does not exist',
        details: 'The profiles table was not found in the public schema',
        message: 'Please run the database setup script: setup_final.sql'
      }, { status: 500 })
    }
    
    // Check if profiles table exists and try to query it
    const { data: profiles, error: profilesError } = await supabase
      .from('profiles')
      .select('*')
      .limit(1)
    
    if (profilesError) {
      console.error('❌ Profiles table query error:', profilesError)
      return NextResponse.json({
        success: false,
        error: 'Profiles table query error',
        details: profilesError,
        message: 'The profiles table exists but cannot be queried. Check RLS policies.'
      }, { status: 500 })
    }
    
    // Check current user
    const { data: { user }, error: userError } = await supabase.auth.getUser()
    
    if (userError) {
      console.error('❌ User auth error:', userError)
      return NextResponse.json({
        success: false,
        error: 'User authentication error',
        details: userError
      }, { status: 500 })
    }
    
    return NextResponse.json({
      success: true,
      user: user ? { id: user.id, email: user.email } : null,
      profilesCount: profiles?.length || 0,
      profilesTableExists: true,
      message: 'Database connection successful'
    })
    
  } catch (error) {
    console.error('❌ Database test error:', error)
    return NextResponse.json({
      success: false,
      error: 'Database test failed',
      details: error instanceof Error ? error.message : 'Unknown error'
    }, { status: 500 })
  }
}
