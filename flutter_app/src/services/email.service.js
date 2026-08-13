const { Resend } = require('resend');

/**
 * Email Service
 * ---------------------------------------------------------------------
 * Sends transactional, branded emails (new-account welcome, password
 * reset notifications) via Resend. Designed to fail safe: if RESEND_API_KEY
 * is missing or the Resend API call errors, callers get a structured
 * { sent: false, error } result instead of an unhandled exception — user
 * creation / password reset must NEVER fail just because the email did.
 * ---------------------------------------------------------------------
 */

const APP_NAME = process.env.APP_NAME || 'MUST EMR';
const SUPPORT_EMAIL = process.env.SUPPORT_EMAIL || 'support@mustteachemr.mw';
const FRONTEND_URL = (process.env.FRONTEND_URL || 'https://mustteach-emr-app.vercel.app/').replace(/\/$/, '');
const EMAIL_FROM = process.env.EMAIL_FROM || 'MUST EMR <onboarding@mustteachemr.mw>';

const resend = process.env.RESEND_API_KEY ? new Resend(process.env.RESEND_API_KEY) : null;

// ---------------------------------------------------------------------
// Logo images — hosted, referenced by URL directly in the HTML.
// ---------------------------------------------------------------------
const MUST_LOGO_URL = 'https://mail.ntchentchecbcc.com/must.png';
const GLOBAL_LOGO_URL = 'https://mail.ntchentchecbcc.com/global.png';

// Human-readable role label, e.g. "clinical_officer" -> "Clinical Officer"
const humanizeRole = (role) => {
  if (!role) return 'Staff';
  return role
    .toString()
    .split('_')
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ');
};

const escapeHtml = (value) =>
  String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');

/**
 * Shared full-page HTML shell — header with the two brand logos (left/
 * right), a colored ribbon, the supplied content block, and a footer.
 * Table-based layout deliberately (not flex/grid) for consistent
 * rendering across Outlook, Gmail, and mobile mail clients.
 */
const renderShell = ({ preheader, bodyHtml }) => `
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>${escapeHtml(APP_NAME)}</title>
</head>
<body style="margin:0; padding:0; background-color:#F5F5F5; font-family:'Segoe UI', Roboto, Helvetica, Arial, sans-serif;">
  <span style="display:none; font-size:1px; color:#F5F5F5; line-height:1px; max-height:0; max-width:0; opacity:0; overflow:hidden;">
    ${escapeHtml(preheader)}
  </span>
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color:#F5F5F5; padding:24px 0;">
    <tr>
      <td align="center">
        <table role="presentation" width="600" cellpadding="0" cellspacing="0" style="width:600px; max-width:600px; background-color:#FFFFFF; border:1px solid #D9D9D9;">

          <!-- Header: logo left, logo right -->
          <tr>
            <td style="background-color:#FFFFFF; padding:22px 28px; border-bottom:3px solid #317D4A;">
              <table role="presentation" width="100%" cellpadding="0" cellspacing="0">
                <tr>
                  <td align="left" valign="middle">
                    <img src="${MUST_LOGO_URL}" height="42" alt="MUST" style="display:block; height:42px; width:auto;" />
                  </td>
                  <td align="right" valign="middle">
                    <img src="${GLOBAL_LOGO_URL}" height="36" alt="Partner" style="display:block; height:36px; width:auto;" />
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Body -->
          <tr>
            <td style="padding:32px 28px;">
              ${bodyHtml}
            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td style="background-color:#F5F5F5; padding:20px 28px; border-top:1px solid #D9D9D9;">
              <p style="margin:0 0 6px 0; font-size:12px; line-height:1.6; color:#5C5C5C;">
                This is an automated message from <strong>${escapeHtml(APP_NAME)}</strong>. Please do not reply directly to this email.
              </p>
              <p style="margin:0; font-size:12px; line-height:1.6; color:#5C5C5C;">
                Need help? Contact <a href="mailto:${escapeHtml(SUPPORT_EMAIL)}" style="color:#317D4A; text-decoration:none;">${escapeHtml(SUPPORT_EMAIL)}</a>
              </p>
            </td>
          </tr>

        </table>
        <table role="presentation" width="600" cellpadding="0" cellspacing="0" style="width:600px; max-width:600px;">
          <tr>
            <td align="center" style="padding:16px 10px 0 10px;">
              <p style="margin:0; font-size:11px; color:#9A9A9A;">
                &copy; ${new Date().getFullYear()} ${escapeHtml(APP_NAME)}. All rights reserved.
              </p>
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
`;

const credentialsBlock = ({ email, tempPassword, loginUrl }) => `
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color:#F5F5F5; border:1px solid #D9D9D9; margin:22px 0;">
  <tr>
    <td style="padding:18px 20px;">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0">
        <tr>
          <td style="padding:6px 0; font-size:12px; color:#5C5C5C; width:130px;">Login email</td>
          <td style="padding:6px 0; font-size:13.5px; color:#1C1C1C; font-weight:600;">${escapeHtml(email)}</td>
        </tr>
        <tr>
          <td style="padding:6px 0; font-size:12px; color:#5C5C5C;">Temporary password</td>
          <td style="padding:6px 0;">
            <span style="display:inline-block; font-family:'Courier New', Courier, monospace; font-size:15px; font-weight:700; letter-spacing:0.5px; color:#243694; background-color:#EAEDF8; border:1px solid #243694; padding:4px 10px;">${escapeHtml(tempPassword)}</span>
          </td>
        </tr>
      </table>
    </td>
  </tr>
</table>
<table role="presentation" cellpadding="0" cellspacing="0" style="margin:8px 0 22px 0;">
  <tr>
    <td align="center" style="background-color:#317D4A;">
      <a href="${escapeHtml(loginUrl)}" target="_blank" style="display:inline-block; padding:13px 32px; font-size:14px; font-weight:700; color:#FFFFFF; text-decoration:none;">
        Log in to ${escapeHtml(APP_NAME)}
      </a>
    </td>
  </tr>
</table>
<p style="margin:0 0 4px 0; font-size:12px; color:#9A9A9A;">
  Or copy this link into your browser: <a href="${escapeHtml(loginUrl)}" style="color:#243694;">${escapeHtml(loginUrl)}</a>
</p>
`;

const securityNotice = () => `
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color:#FBF1E1; border-left:3px solid #B4790E; margin:0 0 22px 0;">
  <tr>
    <td style="padding:14px 16px;">
      <p style="margin:0; font-size:12.5px; line-height:1.6; color:#5C5C5C;">
        <strong style="color:#B4790E;">Security notice:</strong> this password is temporary. You will be asked to set a
        new password the first time you sign in. Never share your login credentials with anyone, including
        colleagues or IT staff — nobody from ${escapeHtml(APP_NAME)} will ever ask for your password by email or phone.
      </p>
    </td>
  </tr>
</table>
`;

/**
 * Send the new-account welcome email: credentials, login link, role/
 * department context, and onboarding guidance.
 */
const sendWelcomeEmail = async ({
  to,
  fullName,
  role,
  tempPassword,
  employeeNo,
  departmentName,
}) => {
  if (!resend) {
    console.error('Email service: RESEND_API_KEY not configured — skipping welcome email send.');
    return { sent: false, error: 'Email service not configured (missing RESEND_API_KEY)' };
  }

  const loginUrl = `${FRONTEND_URL}/login`;
  const firstName = (fullName || '').trim().split(/\s+/)[0] || 'there';

  const bodyHtml = `
    <h1 style="margin:0 0 4px 0; font-size:20px; color:#1C1C1C;">Welcome to ${escapeHtml(APP_NAME)}, ${escapeHtml(firstName)}</h1>
    <p style="margin:0 0 20px 0; font-size:13.5px; line-height:1.7; color:#5C5C5C;">
      An account has been created for you on the ${escapeHtml(APP_NAME)} hospital records system. Here are the
      details of your account and everything you need to sign in for the first time.
    </p>

    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="margin:0 0 4px 0;">
      <tr>
        <td style="padding:5px 0; font-size:12px; color:#5C5C5C; width:130px;">Full name</td>
        <td style="padding:5px 0; font-size:13px; color:#1C1C1C; font-weight:600;">${escapeHtml(fullName)}</td>
      </tr>
      <tr>
        <td style="padding:5px 0; font-size:12px; color:#5C5C5C;">Role</td>
        <td style="padding:5px 0; font-size:13px; color:#1C1C1C; font-weight:600;">${escapeHtml(humanizeRole(role))}</td>
      </tr>
      ${departmentName ? `<tr><td style="padding:5px 0; font-size:12px; color:#5C5C5C;">Department</td><td style="padding:5px 0; font-size:13px; color:#1C1C1C; font-weight:600;">${escapeHtml(departmentName)}</td></tr>` : ''}
      ${employeeNo ? `<tr><td style="padding:5px 0; font-size:12px; color:#5C5C5C;">Employee no.</td><td style="padding:5px 0; font-size:13px; color:#1C1C1C; font-weight:600;">${escapeHtml(employeeNo)}</td></tr>` : ''}
    </table>

    <p style="margin:22px 0 8px 0; font-size:13px; font-weight:700; color:#1C1C1C; text-transform:uppercase; letter-spacing:0.4px;">
      Your login credentials
    </p>
    ${credentialsBlock({ email: to, tempPassword, loginUrl })}
    ${securityNotice()}

    <p style="margin:0 0 8px 0; font-size:13px; font-weight:700; color:#1C1C1C;">Getting started</p>
    <ol style="margin:0 0 20px 0; padding-left:18px; font-size:13px; line-height:1.9; color:#5C5C5C;">
      <li>Open the login link above and sign in with the email and temporary password shown.</li>
      <li>Set a new, private password when prompted.</li>
      <li>If you use the mobile app, you can also work offline — your changes sync automatically once you're back online.</li>
    </ol>

    <p style="margin:0; font-size:13px; line-height:1.7; color:#5C5C5C;">
      If you weren't expecting this account or believe it was created in error, please contact your system
      administrator or reply to <a href="mailto:${escapeHtml(SUPPORT_EMAIL)}" style="color:#243694;">${escapeHtml(SUPPORT_EMAIL)}</a> right away.
    </p>
  `;

  const html = renderShell({
    preheader: `Your ${APP_NAME} account is ready — sign in with your temporary password.`,
    bodyHtml,
  });

  try {
    const { data, error } = await resend.emails.send({
      from: EMAIL_FROM,
      to,
      subject: `Welcome to ${APP_NAME} — your account is ready`,
      html,
    });

    if (error) {
      console.error('Email service: Resend welcome-email error:', error);
      return { sent: false, error: error.message || 'Failed to send email' };
    }

    return { sent: true, id: data?.id };
  } catch (err) {
    console.error('Email service: unexpected welcome-email failure:', err);
    return { sent: false, error: err.message || 'Unexpected email error' };
  }
};

/**
 * Send a notification when an admin resets a user's password, including
 * the new temporary password so the user can log back in.
 */
const sendPasswordResetEmail = async ({ to, fullName, tempPassword }) => {
  if (!resend) {
    console.error('Email service: RESEND_API_KEY not configured — skipping password-reset email send.');
    return { sent: false, error: 'Email service not configured (missing RESEND_API_KEY)' };
  }

  const loginUrl = `${FRONTEND_URL}/login`;
  const firstName = (fullName || '').trim().split(/\s+/)[0] || 'there';

  const bodyHtml = `
    <h1 style="margin:0 0 4px 0; font-size:20px; color:#1C1C1C;">Your password has been reset</h1>
    <p style="margin:0 0 20px 0; font-size:13.5px; line-height:1.7; color:#5C5C5C;">
      Hi ${escapeHtml(firstName)}, an administrator reset the password on your ${escapeHtml(APP_NAME)} account.
      Use the temporary password below to sign back in.
    </p>

    <p style="margin:0 0 8px 0; font-size:13px; font-weight:700; color:#1C1C1C; text-transform:uppercase; letter-spacing:0.4px;">
      Your new login credentials
    </p>
    ${credentialsBlock({ email: to, tempPassword, loginUrl })}
    ${securityNotice()}

    <p style="margin:0; font-size:13px; line-height:1.7; color:#5C5C5C;">
      If you did not request this change, contact your system administrator immediately at
      <a href="mailto:${escapeHtml(SUPPORT_EMAIL)}" style="color:#243694;">${escapeHtml(SUPPORT_EMAIL)}</a>.
    </p>
  `;

  const html = renderShell({
    preheader: `Your ${APP_NAME} password was reset — sign in with your new temporary password.`,
    bodyHtml,
  });

  try {
    const { data, error } = await resend.emails.send({
      from: EMAIL_FROM,
      to,
      subject: `${APP_NAME} — your password has been reset`,
      html,
    });

    if (error) {
      console.error('Email service: Resend password-reset email error:', error);
      return { sent: false, error: error.message || 'Failed to send email' };
    }

    return { sent: true, id: data?.id };
  } catch (err) {
    console.error('Email service: unexpected password-reset email failure:', err);
    return { sent: false, error: err.message || 'Unexpected email error' };
  }
};

/**
 * Send the "forgot password" one-time code. Mirrors sendPasswordResetEmail's
 * branding but with a numeric OTP block instead of credentials — this is
 * consumed by the new self-service forgot-password flow (verified the same
 * way login's MFA step verifies a code — see mfa.controller.js), NOT the
 * admin-driven "reset a user's password" flow above, which still emails a
 * new temporary password directly since there's no self-service OTP step
 * in that path.
 */
const sendPasswordResetOtpEmail = async ({ to, fullName, otp, expiresInMinutes = 10 }) => {
  if (!resend) {
    console.error('Email service: RESEND_API_KEY not configured — skipping password-reset OTP email send.');
    return { sent: false, error: 'Email service not configured (missing RESEND_API_KEY)' };
  }

  const firstName = (fullName || '').trim().split(/\s+/)[0] || 'there';

  const bodyHtml = `
    <h1 style="margin:0 0 4px 0; font-size:20px; color:#1C1C1C;">Reset your password</h1>
    <p style="margin:0 0 20px 0; font-size:13.5px; line-height:1.7; color:#5C5C5C;">
      Hi ${escapeHtml(firstName)}, we received a request to reset the password on your ${escapeHtml(APP_NAME)}
      account. Enter the code below in the app to continue.
    </p>

    <table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 8px 0;">
      <tr>
        <td align="center" style="background-color:#EAEDF8; border:1px solid #243694; padding:16px 32px;">
          <span style="display:block; font-family:'Courier New', Courier, monospace; font-size:32px; font-weight:700; letter-spacing:8px; color:#243694;">${escapeHtml(otp)}</span>
        </td>
      </tr>
    </table>
    <p style="margin:0 0 22px 0; font-size:12px; color:#9A9A9A;">
      This code expires in ${expiresInMinutes} minutes.
    </p>

    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color:#FBF1E1; border-left:3px solid #B4790E; margin:0 0 22px 0;">
      <tr>
        <td style="padding:14px 16px;">
          <p style="margin:0; font-size:12.5px; line-height:1.6; color:#5C5C5C;">
            <strong style="color:#B4790E;">Security notice:</strong> if you didn't request this, you can safely
            ignore this email — your password won't change unless this code is entered. Never share this code
            with anyone, including colleagues or IT staff.
          </p>
        </td>
      </tr>
    </table>

    <p style="margin:0; font-size:13px; line-height:1.7; color:#5C5C5C;">
      Need help? Contact <a href="mailto:${escapeHtml(SUPPORT_EMAIL)}" style="color:#243694;">${escapeHtml(SUPPORT_EMAIL)}</a>.
    </p>
  `;

  const html = renderShell({
    preheader: `Your ${APP_NAME} password reset code is ${otp} — expires in ${expiresInMinutes} minutes.`,
    bodyHtml,
  });

  try {
    const { data, error } = await resend.emails.send({
      from: EMAIL_FROM,
      to,
      subject: `${APP_NAME} — your password reset code`,
      html,
    });

    if (error) {
      console.error('Email service: Resend password-reset-OTP email error:', error);
      return { sent: false, error: error.message || 'Failed to send email' };
    }

    return { sent: true, id: data?.id };
  } catch (err) {
    console.error('Email service: unexpected password-reset-OTP email failure:', err);
    return { sent: false, error: err.message || 'Unexpected email error' };
  }
};

module.exports = {
  sendWelcomeEmail,
  sendPasswordResetEmail,
  sendPasswordResetOtpEmail,
  humanizeRole,
};
