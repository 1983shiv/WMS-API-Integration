import { createClient } from '@/lib/supabase/server'
import { NextRequest, NextResponse } from 'next/server'
import { MintsoftApiClient } from '@/lib/mintsoft'

export async function GET(request: NextRequest) {
  try {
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

    // Parse query parameters
    const { searchParams } = new URL(request.url)
    const page = parseInt(searchParams.get('page') || '1')
    const limit = parseInt(searchParams.get('limit') || '20')
    const status = searchParams.get('status') || undefined
    const dateFrom = searchParams.get('dateFrom') || undefined
    const dateTo = searchParams.get('dateTo') || undefined
    const customerName = searchParams.get('customerName') || undefined

    // Initialize Mintsoft API client
    const mintsoftClient = new MintsoftApiClient({
      apiKey: profile.mintsoft_api_key
    })

    const startTime = Date.now()

    // Search orders
    const result = await mintsoftClient.searchOrders({
      page,
      limit,
      status,
      dateFrom,
      dateTo,
      customerName
    })

    const endTime = Date.now()
    const responseTime = endTime - startTime

    // Log API call
    await supabase
      .from('api_logs')
      .insert({
        user_id: user.id,
        endpoint: '/api/mintsoft/orders',
        method: 'GET',
        status_code: result.success ? 200 : 500,
        response_time_ms: responseTime
      })

    if (!result.success) {
      return NextResponse.json(
        { error: result.error || 'Failed to fetch orders' },
        { status: 500 }
      )
    }

    return NextResponse.json({
      success: true,
      data: result.data,
      pagination: {
        page,
        limit,
        total: result.data?.length || 0
      }
    })

  } catch (error) {
    console.error('Orders API error:', error)
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    )
  }
}
