import { createClient } from '@/lib/supabase/server'
import { NextRequest, NextResponse } from 'next/server'
import { MintsoftApiClient } from '@/lib/mintsoft'

export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const { id } = await params
    const supabase = await createClient()
    
    // Get current user
    const { data: { user }, error: authError } = await supabase.auth.getUser()
    
    if (authError || !user) {
      return NextResponse.json(
        { error: 'Unauthorized' },
        { status: 401 }
      )
    }

    // Get user profile with API key
    const { data: profile, error: profileError } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', user.id)
      .single()

    if (profileError || !profile) {
      return NextResponse.json(
        { error: 'Profile not found' },
        { status: 404 }
      )
    }

    if (!profile.mintsoft_api_key) {
      return NextResponse.json(
        { error: 'Mintsoft API key not configured. Please contact your administrator.' },
        { status: 400 }
      )
    }

    // Initialize Mintsoft API client
    const mintsoftClient = new MintsoftApiClient({
      apiKey: profile.mintsoft_api_key
    })

    const startTime = Date.now()

    // Get order by ID
    const result = await mintsoftClient.getOrder(id)

    const endTime = Date.now()
    const responseTime = endTime - startTime

    // Log API call
    await supabase
      .from('api_logs')
      .insert({
        user_id: user.id,
        endpoint: `/api/mintsoft/orders/${id}`,
        method: 'GET',
        status_code: result.success ? 200 : 404,
        response_time_ms: responseTime
      })

    if (!result.success) {
      return NextResponse.json(
        { error: result.error || 'Order not found' },
        { status: 404 }
      )
    }

    return NextResponse.json({
      success: true,
      data: result.data
    })

  } catch (error) {
    console.error('Order API error:', error)
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    )
  }
}
