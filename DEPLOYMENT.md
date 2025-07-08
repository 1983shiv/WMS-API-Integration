# Deployment Guide

This guide covers deploying the Secure Client Portal to production.

## Supabase Setup

### 1. Create Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Click "New Project"
3. Choose organization and fill project details
4. Wait for project to be created

### 2. Configure Database
1. Go to SQL Editor in Supabase dashboard
2. Copy and paste the contents of `database/setup.sql`
3. Run the script to create tables and policies

### 3. Get API Keys
1. Go to Settings > API
2. Copy the following values:
   - Project URL
   - `anon` public key
   - `service_role` secret key (keep this secure!)

### 4. Configure Authentication
1. Go to Authentication > Settings
2. Configure email settings:
   - Set up SMTP (optional, uses Supabase's by default)
   - Customize email templates if needed
3. Set site URL to your production domain
4. Add redirect URLs for magic links

## Vercel Deployment

### 1. Connect Repository
1. Go to [vercel.com](https://vercel.com)
2. Import your GitHub repository
3. Select the project and confirm import

### 2. Configure Environment Variables
In Vercel dashboard, go to Settings > Environment Variables and add:

```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key
JWT_SECRET=your-strong-random-jwt-secret
NEXTAUTH_URL=https://your-domain.vercel.app
NEXTAUTH_SECRET=your-strong-random-nextauth-secret
```

### 3. Deploy
1. Trigger deployment from Vercel dashboard
2. Wait for build to complete
3. Visit your deployed URL

## Alternative Deployment Options

### Railway
1. Connect GitHub repository to Railway
2. Set environment variables in Railway dashboard
3. Deploy automatically

### DigitalOcean App Platform
1. Create new app from GitHub repository
2. Configure environment variables
3. Set build and run commands:
   - Build: `npm run build`
   - Run: `npm start`

### Self-Hosted (Docker)

Create `Dockerfile`:
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .
RUN npm run build

EXPOSE 3000

CMD ["npm", "start"]
```

Build and run:
```bash
docker build -t secure-client-portal .
docker run -p 3000:3000 --env-file .env secure-client-portal
```

## Post-Deployment Setup

### 1. Create Admin User
1. Visit your deployed site
2. Sign up with your admin email
3. Go to Supabase dashboard > Authentication > Users
4. Update your user's role to 'admin' in the profiles table

### 2. Test Functionality
1. Log in as admin
2. Create a test client
3. Test client login and dashboard access
4. Verify Mintsoft API integration works

### 3. Configure Domain (Optional)
1. Add custom domain in Vercel
2. Update NEXTAUTH_URL environment variable
3. Update Supabase auth settings with new domain

## Security Checklist

### Environment Variables
- [ ] All secrets are properly set
- [ ] JWT_SECRET is a strong random string
- [ ] SUPABASE_SERVICE_ROLE_KEY is kept secure
- [ ] No secrets are committed to git

### Database Security
- [ ] RLS policies are enabled and tested
- [ ] Service role key is only used server-side
- [ ] Database backups are configured

### Application Security
- [ ] HTTPS is enforced (automatic on Vercel)
- [ ] CORS is properly configured
- [ ] Rate limiting is in place (optional)
- [ ] Error messages don't leak sensitive info

## Monitoring and Maintenance

### Error Monitoring
Consider adding error monitoring services:
- Sentry for error tracking
- LogRocket for session replay
- Uptime monitoring services

### Database Monitoring
- Monitor Supabase dashboard for usage
- Set up alerts for high usage
- Regular database backups

### Performance Monitoring
- Use Vercel Analytics
- Monitor Core Web Vitals
- Set up alerts for performance issues

## Troubleshooting

### Build Failures
- Check all environment variables are set
- Verify TypeScript types are correct
- Check for missing dependencies

### Authentication Issues
- Verify Supabase configuration
- Check redirect URLs in auth settings
- Test email delivery

### API Integration Issues
- Test Mintsoft API keys independently
- Check network connectivity
- Review API rate limits

## Support and Updates

### Keeping Updated
- Regularly update dependencies
- Monitor for security updates
- Test updates in staging first

### Getting Help
- Check Vercel deployment logs
- Review Supabase dashboard for errors
- Test locally with production environment variables
