# Testing Guide

This guide covers how to test the Secure Client Portal application.

## Local Testing Setup

### 1. Install Dependencies
```bash
npm install
```

### 2. Environment Configuration
Ensure `.env.local` is properly configured with test values:
```env
NEXT_PUBLIC_SUPABASE_URL=https://your-test-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_test_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_test_service_role_key
JWT_SECRET=test_jwt_secret_key
NEXTAUTH_URL=http://localhost:3000
NEXTAUTH_SECRET=test_nextauth_secret
```

### 3. Database Setup
1. Create a test Supabase project
2. Run the `database/setup.sql` script
3. Verify tables are created correctly

### 4. Start Development Server
```bash
npm run dev
```

## Manual Testing Scenarios

### Authentication Flow

#### Test 1: User Registration
1. Navigate to `/signup`
2. Enter valid email and password
3. Verify confirmation email is sent
4. Click confirmation link
5. Verify user can log in

**Expected Result:**
- User receives confirmation email
- Email verification works
- User can successfully log in after verification

#### Test 2: Email/Password Login
1. Navigate to `/login`
2. Enter valid credentials
3. Click "Sign in"
4. Verify redirect to dashboard

**Expected Result:**
- Successful login redirects to `/dashboard`
- Invalid credentials show error message

#### Test 3: Magic Link Login
1. Navigate to `/login`
2. Click "Or sign in with magic link"
3. Enter email address
4. Check email for magic link
5. Click magic link

**Expected Result:**
- Magic link email is sent
- Link successfully logs user in
- User redirected to dashboard

#### Test 4: Route Protection
1. Try accessing `/dashboard` without login
2. Try accessing `/admin` without login
3. Try accessing `/admin` as regular user

**Expected Result:**
- Unauthorized users redirected to login
- Non-admin users can't access admin panel

### Admin Functionality

#### Test 5: Admin Panel Access
1. Log in as admin user
2. Navigate to `/admin`
3. Verify admin panel loads

**Expected Result:**
- Admin can access admin panel
- Client list displays correctly

#### Test 6: Client Creation
1. In admin panel, click "Add Client"
2. Fill in client details:
   - Email: test@example.com
   - Full Name: Test User
   - Role: client
   - Mintsoft API Key: test_api_key
3. Click "Create Client"

**Expected Result:**
- Client is created successfully
- Invitation email is sent
- Client appears in client list

#### Test 7: Client Management
1. Edit an existing client
2. Update their API key
3. Save changes
4. Delete a test client

**Expected Result:**
- Client details can be updated
- API key changes are saved
- Client deletion works correctly

### Client Dashboard

#### Test 8: Dashboard Access
1. Log in as regular client
2. Navigate to `/dashboard`
3. Verify dashboard loads

**Expected Result:**
- Dashboard shows user information
- API key status is displayed

#### Test 9: Order Search (with API key)
1. Configure client with valid Mintsoft API key
2. Log in as that client
3. Use order search functionality
4. Try different filters

**Expected Result:**
- Orders load from Mintsoft API
- Search filters work correctly
- Data displays properly

#### Test 10: Order Search (without API key)
1. Log in as client without API key
2. Navigate to dashboard

**Expected Result:**
- Warning message about missing API key
- Instructions to contact administrator

### Error Handling

#### Test 11: Invalid API Key
1. Configure client with invalid API key
2. Try to search orders
3. Verify error handling

**Expected Result:**
- Appropriate error message displayed
- Application doesn't crash

#### Test 12: Network Issues
1. Simulate network connectivity issues
2. Try various operations
3. Verify error handling

**Expected Result:**
- Graceful error handling
- User-friendly error messages

## Security Testing

### Test 13: SQL Injection
1. Try SQL injection in form fields
2. Verify input sanitization

**Expected Result:**
- No SQL injection vulnerabilities
- Inputs are properly sanitized

### Test 14: XSS Protection
1. Try XSS attacks in input fields
2. Verify output encoding

**Expected Result:**
- No XSS vulnerabilities
- Outputs are properly encoded

### Test 15: API Key Security
1. Check browser network tab
2. Verify API keys are never exposed
3. Check local storage and cookies

**Expected Result:**
- API keys never appear in frontend
- Sensitive data not stored in browser

## Performance Testing

### Test 16: Page Load Times
1. Test page load times on different devices
2. Check Core Web Vitals
3. Verify responsive design

**Expected Result:**
- Fast page load times
- Good performance scores
- Mobile-friendly design

### Test 17: API Response Times
1. Test API endpoint response times
2. Check with different data volumes
3. Verify pagination works

**Expected Result:**
- Fast API responses
- Efficient data loading
- Pagination prevents overload

## Automated Testing

### Unit Tests (Future Enhancement)
```bash
# Install testing dependencies
npm install --save-dev @testing-library/react @testing-library/jest-dom jest

# Run tests
npm test
```

### Integration Tests (Future Enhancement)
```bash
# Install Cypress
npm install --save-dev cypress

# Run integration tests
npx cypress open
```

## Test Data Management

### Creating Test Users
1. **Admin User:**
   - Email: admin@test.com
   - Password: Admin123!
   - Role: admin

2. **Client User:**
   - Email: client@test.com
   - Password: Client123!
   - Role: client
   - API Key: test_mintsoft_key

### Test API Keys
- Use test/demo API keys for Mintsoft
- Don't use production keys in testing
- Verify key rotation works

## Common Issues and Solutions

### Authentication Issues
- **Issue:** Login redirects to login page
- **Solution:** Check JWT_SECRET is set correctly

### Database Issues
- **Issue:** Tables not found
- **Solution:** Run database setup script

### API Integration Issues
- **Issue:** API calls failing
- **Solution:** Verify API key format and permissions

## Deployment Testing

### Staging Environment
1. Deploy to staging environment
2. Run full test suite
3. Verify environment variables
4. Test with production-like data

### Production Deployment
1. Run smoke tests after deployment
2. Monitor error logs
3. Test critical user journeys
4. Verify SSL certificate

## Testing Checklist

Before deployment, ensure:
- [ ] All authentication flows work
- [ ] Admin panel functions correctly
- [ ] Client dashboard loads properly
- [ ] API integration works
- [ ] Error handling is appropriate
- [ ] Security measures are in place
- [ ] Performance is acceptable
- [ ] Mobile responsiveness works
- [ ] Email delivery functions
- [ ] Database operations work correctly
