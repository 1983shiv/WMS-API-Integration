import { createClient } from '@/lib/supabase/server'

export default async function DebugPage() {
  const supabase = await createClient()
  
  // Test 1: Check authentication
  const { data: { user }, error: authError } = await supabase.auth.getUser()
  
  // Test 2: Check database connection
  let tableExists = false
  let profilesData = null
  let dbError = null
  
  try {
    const { data, error } = await supabase
      .from('profiles')
      .select('*')
      .limit(5)
    
    if (error) {
      dbError = error
    } else {
      tableExists = true
      profilesData = data
    }
  } catch (error) {
    dbError = error
  }
  
  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">🔍 Debug Information</h1>
        
        {/* Authentication Status */}
        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <h2 className="text-xl font-semibold mb-4">Authentication Status</h2>
          {authError ? (
            <div className="text-red-600">
              <p><strong>Error:</strong> {authError.message}</p>
            </div>
          ) : user ? (
            <div className="text-green-600">
              <p><strong>✅ User authenticated</strong></p>
              <p><strong>ID:</strong> {user.id}</p>
              <p><strong>Email:</strong> {user.email}</p>
              <p><strong>Created:</strong> {new Date(user.created_at).toLocaleString()}</p>
            </div>
          ) : (
            <div className="text-yellow-600">
              <p><strong>⚠️ No user authenticated</strong></p>
            </div>
          )}
        </div>
        
        {/* Database Status */}
        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <h2 className="text-xl font-semibold mb-4">Database Status</h2>
          {dbError ? (
            <div className="text-red-600">
              <p><strong>❌ Database Error:</strong></p>
              <pre className="bg-red-50 p-4 rounded mt-2 text-sm overflow-x-auto">
                {JSON.stringify(dbError, null, 2)}
              </pre>
              <div className="mt-4 p-4 bg-yellow-50 rounded">
                <p><strong>💡 Solution:</strong></p>
                <p>The profiles table doesn&apos;t exist. You need to run the database setup script:</p>
                <ol className="list-decimal ml-6 mt-2">
                  <li>Go to your Supabase dashboard</li>
                  <li>Navigate to SQL Editor</li>
                  <li>Copy and paste the contents of <code>database/setup.sql</code></li>
                  <li>Run the script</li>
                </ol>
              </div>
            </div>
          ) : tableExists ? (
            <div className="text-green-600">
              <p><strong>✅ Database connected successfully</strong></p>
              <p><strong>Profiles table exists:</strong> Yes</p>
              <p><strong>Profile records:</strong> {profilesData?.length || 0}</p>
              {profilesData && profilesData.length > 0 && (
                <div className="mt-4">
                  <p><strong>Sample profiles:</strong></p>
                  <pre className="bg-green-50 p-4 rounded mt-2 text-sm overflow-x-auto">
                    {JSON.stringify(profilesData, null, 2)}
                  </pre>
                </div>
              )}
            </div>
          ) : (
            <div className="text-yellow-600">
              <p><strong>⚠️ Database connection status unknown</strong></p>
            </div>
          )}
        </div>
        
        {/* Environment Check */}
        <div className="bg-white rounded-lg shadow p-6">
          <h2 className="text-xl font-semibold mb-4">Environment Configuration</h2>
          <div className="space-y-2 text-sm">
            <p><strong>Supabase URL:</strong> {process.env.NEXT_PUBLIC_SUPABASE_URL ? '✅ Set' : '❌ Missing'}</p>
            <p><strong>Supabase Anon Key:</strong> {process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ? '✅ Set' : '❌ Missing'}</p>
            <p><strong>Service Role Key:</strong> {process.env.SUPABASE_SERVICE_ROLE_KEY ? '✅ Set' : '❌ Missing'}</p>
            <p><strong>JWT Secret:</strong> {process.env.JWT_SECRET ? '✅ Set' : '❌ Missing'}</p>
          </div>
        </div>
        
        {/* Next Steps */}
        <div className="bg-blue-50 rounded-lg p-6 mt-6">
          <h2 className="text-xl font-semibold mb-4">🚀 Next Steps</h2>
          <ol className="list-decimal ml-6 space-y-2">
            <li>If you see database errors, run the <code>database/setup.sql</code> script in Supabase</li>
            <li>If authentication is working but no profile, the updated code will create one automatically</li>
            <li>Try accessing the dashboard again after fixing any issues</li>
          </ol>
        </div>
      </div>
    </div>
  )
}
