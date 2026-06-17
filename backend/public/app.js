const API_URL = ''; // Same origin

// Store data globally for local search filtering
let allUsers = [];
let allBookings = [];

document.addEventListener('DOMContentLoaded', () => {
  // Initialize navigation tabs
  const menuItems = document.querySelectorAll('.menu-item');
  menuItems.forEach(item => {
    item.addEventListener('click', (e) => {
      e.preventDefault();
      const tabName = item.getAttribute('data-tab');
      switchTab(tabName);
    });
  });

  // Load initial data
  refreshData();
});

// Switch visible views/tabs
function switchTab(tabName) {
  // Update active sidebar item
  document.querySelectorAll('.menu-item').forEach(item => {
    if (item.getAttribute('data-tab') === tabName) {
      item.classList.add('active');
    } else {
      item.classList.remove('active');
    }
  });

  // Update visible content view
  document.querySelectorAll('.content-view').forEach(view => {
    if (view.id === tabName) {
      view.classList.add('active');
    } else {
      view.classList.remove('active');
    }
  });
}

// Refresh all dashboard data
async function refreshData() {
  await fetchStats();
  await fetchUsers();
  await fetchBookings();
  await fetchNotifications();
}

// Format Currency to IDR (e.g. 500000 -> Rp500.000)
function formatCurrency(amount) {
  if (amount === undefined || amount === null) return 'Rp0';
  return new Intl.NumberFormat('id-ID', {
    style: 'currency',
    currency: 'IDR',
    maximumFractionDigits: 0
  }).format(amount);
}

// Format Date (e.g. ISO -> dd MMM yyyy, HH:mm)
function formatDate(dateString) {
  if (!dateString) return '-';
  try {
    const d = new Date(dateString);
    if (isNaN(d.getTime())) return dateString; // Fallback if already formatted in Flutter
    const options = { day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' };
    return d.toLocaleDateString('id-ID', options);
  } catch (e) {
    return dateString;
  }
}

// Toast Feedback System
function showToast(message, type = 'success') {
  // Remove existing toast if present
  const oldToast = document.querySelector('.toast-msg');
  if (oldToast) oldToast.remove();

  const toast = document.createElement('div');
  toast.className = `toast-msg ${type}`;
  
  let icon = 'check_circle';
  if (type === 'error') icon = 'error';
  else if (type === 'info') icon = 'info';

  toast.innerHTML = `
    <span class="material-icons-round">${icon}</span>
    <span>${message}</span>
  `;
  document.body.appendChild(toast);

  // Trigger animation reflow
  setTimeout(() => toast.classList.add('show'), 50);

  // Hide toast after 3.5 seconds
  setTimeout(() => {
    toast.classList.remove('show');
    setTimeout(() => toast.remove(), 300);
  }, 3500);
}

// Fetch dashboard statistical aggregates
async function fetchStats() {
  try {
    const response = await fetch(`${API_URL}/api/stats`);
    if (!response.ok) throw new Error('Failed to fetch stats');
    const data = await response.json();

    document.getElementById('stat-revenue').textContent = formatCurrency(data.totalRevenue);
    document.getElementById('stat-bookings').textContent = data.totalBookings;
    document.getElementById('stat-users').textContent = data.activeUsers;
    document.getElementById('stat-pending').textContent = data.pendingBookings;
  } catch (err) {
    console.error('Error loading stats:', err);
    showToast('Gagal memuat statistik ringkasan', 'error');
  }
}

// Fetch all registered users
async function fetchUsers() {
  try {
    const response = await fetch(`${API_URL}/api/users`);
    if (!response.ok) throw new Error('Failed to fetch users');
    allUsers = await response.json();

    renderUsersTable(allUsers);
    populateUserDropdown(allUsers);
    renderRecentUsers(allUsers);
  } catch (err) {
    console.error('Error loading users:', err);
    showToast('Gagal memuat daftar pengguna', 'error');
  }
}

// Populate Users Table
function renderUsersTable(users) {
  const tbody = document.getElementById('users-table-body');
  if (users.length === 0) {
    tbody.innerHTML = `<tr><td colspan="6" class="empty-cell">Tidak ada data pengguna ditemukan</td></tr>`;
    return;
  }

  tbody.innerHTML = users.map(user => {
    const initials = user.name.split(' ').map(n => n[0]).join('').substring(0, 2).toUpperCase();
    const statusClass = user.is_blocked ? 'badge-danger' : 'badge-success';
    const statusText = user.is_blocked ? 'Diblokir' : 'Aktif';
    
    const actionBtn = user.is_blocked 
      ? `<button class="action-btn btn-activate" onclick="toggleUserStatus('${user.uid}', false)">Buka Blokir</button>`
      : `<button class="action-btn btn-block" onclick="toggleUserStatus('${user.uid}', true)">Blokir</button>`;

    return `
      <tr>
        <td>
          <div class="user-td-info">
            <div class="user-avatar-small">${initials}</div>
            <span class="user-name-small">${user.name}</span>
          </div>
        </td>
        <td>${user.email}</td>
        <td>${user.phone || '-'}</td>
        <td style="text-transform: capitalize;">${user.provider}</td>
        <td><span class="badge ${statusClass}">${statusText}</span></td>
        <td>${actionBtn}</td>
      </tr>
    `;
  }).join('');
}

// Populate Recent Users inside Dashboard
function renderRecentUsers(users) {
  const tbody = document.querySelector('#recent-users-table tbody');
  const recent = users.slice(0, 5);

  if (recent.length === 0) {
    tbody.innerHTML = `<tr><td colspan="3" class="empty-cell">Belum ada pengguna terdaftar</td></tr>`;
    return;
  }

  tbody.innerHTML = recent.map(user => {
    const initials = user.name.split(' ').map(n => n[0]).join('').substring(0, 2).toUpperCase();
    const statusClass = user.is_blocked ? 'badge-danger' : 'badge-success';
    const statusText = user.is_blocked ? 'Diblokir' : 'Aktif';

    return `
      <tr>
        <td>
          <div class="user-td-info">
            <div class="user-avatar-small">${initials}</div>
            <div style="display: flex; flex-direction: column;">
              <span class="user-name-small" style="font-size: 13px;">${user.name}</span>
              <span style="font-size: 11px; color: var(--text-muted);">${user.email}</span>
            </div>
          </div>
        </td>
        <td style="text-transform: capitalize; font-size: 13px;">${user.provider}</td>
        <td><span class="badge ${statusClass}" style="font-size: 10px; padding: 2px 6px;">${statusText}</span></td>
      </tr>
    `;
  }).join('');
}

// Populate Target User Dropdown in Notifications Form
function populateUserDropdown(users) {
  const select = document.getElementById('notif-user');
  const activeUsers = users.filter(u => !u.is_blocked);
  
  let options = '<option value="all">Kirim ke semua pengguna aktif</option>';
  options += activeUsers.map(user => `
    <option value="${user.uid}">${user.name} (${user.email})</option>
  `).join('');
  
  select.innerHTML = options;
}

// Filter Users table locally by search input
function filterUsersTable() {
  const query = document.getElementById('users-search').value.toLowerCase().trim();
  if (!query) {
    renderUsersTable(allUsers);
    return;
  }

  const filtered = allUsers.filter(user => 
    user.name.toLowerCase().includes(query) || 
    user.email.toLowerCase().includes(query) ||
    (user.phone && user.phone.includes(query))
  );

  renderUsersTable(filtered);
}

// Toggle user blocked state
async function toggleUserStatus(uid, block) {
  const actionText = block ? 'memblokir' : 'mengaktifkan kembali';
  if (!confirm(`Apakah Anda yakin ingin ${actionText} pengguna ini?`)) return;

  try {
    const response = await fetch(`${API_URL}/api/users/${uid}/status`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ isBlocked: block })
    });

    if (!response.ok) throw new Error('Failed to update user status');
    
    showToast(`Pengguna berhasil ${block ? 'diblokir' : 'diaktifkan'}`);
    await refreshData();
  } catch (err) {
    console.error('Error toggling user status:', err);
    showToast('Gagal memperbarui status pengguna', 'error');
  }
}

// Fetch all booking transactions
async function fetchBookings() {
  try {
    const response = await fetch(`${API_URL}/api/bookings`);
    if (!response.ok) throw new Error('Failed to fetch bookings');
    allBookings = await response.json();

    renderBookingsTable(allBookings);
    renderRecentBookings(allBookings);
  } catch (err) {
    console.error('Error loading bookings:', err);
    showToast('Gagal memuat transaksi pesanan', 'error');
  }
}

// Render Bookings/Transactions Table
function renderBookingsTable(bookings) {
  const tbody = document.getElementById('bookings-table-body');
  if (bookings.length === 0) {
    tbody.innerHTML = `<tr><td colspan="9" class="empty-cell">Tidak ada transaksi ditemukan</td></tr>`;
    return;
  }

  tbody.innerHTML = bookings.map(b => {
    let statusClass = 'badge-pending';
    if (b.status === 'Sukses') statusClass = 'badge-success';
    else if (b.status === 'Batal' || b.status === 'Cancelled') statusClass = 'badge-danger';

    // Dropdown to change booking status on the fly
    const options = ['Sukses', 'Pending', 'Batal'].map(state => `
      <option value="${state}" ${b.status === state ? 'selected' : ''}>${state}</option>
    `).join('');

    return `
      <tr>
        <td style="font-family: monospace; font-weight: bold; font-size: 13px;">${b.id.substring(0, 14)}...</td>
        <td>
          <div style="display: flex; flex-direction: column;">
            <span style="font-weight: 600;">${b.guest_name || 'Tamu'}</span>
            <span style="font-size: 11px; color: var(--text-muted);">${b.room_info || '-'}</span>
          </div>
        </td>
        <td>
          <div style="display: flex; flex-direction: column;">
            <span style="font-weight: 600;">${b.title}</span>
            <span style="font-size: 11px; color: var(--text-muted);">${b.room_type || '-'}</span>
          </div>
        </td>
        <td style="font-size: 13px;">${formatDate(b.created_at)}</td>
        <td style="text-align: center;">${b.duration || '-'}</td>
        <td style="font-weight: 600; color: var(--primary);">${formatCurrency(b.total)}</td>
        <td style="font-size: 12px; max-width: 120px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">${b.payment_method || 'Virtual Account'}</td>
        <td><span class="badge ${statusClass}">${b.status}</span></td>
        <td>
          <select class="action-btn" onchange="updateBookingStatus('${b.id}', this.value)" style="padding: 4px 8px; font-size: 12px; width: auto; background-color: rgba(255, 255, 255, 0.05); border: 1px solid var(--border-color);">
            ${options}
          </select>
        </td>
      </tr>
    `;
  }).join('');
}

// Render Recent Bookings in Dashboard
function renderRecentBookings(bookings) {
  const tbody = document.querySelector('#recent-bookings-table tbody');
  const recent = bookings.slice(0, 5);

  if (recent.length === 0) {
    tbody.innerHTML = `<tr><td colspan="5" class="empty-cell">Belum ada transaksi masuk</td></tr>`;
    return;
  }

  tbody.innerHTML = recent.map(b => {
    let statusClass = 'badge-pending';
    if (b.status === 'Sukses') statusClass = 'badge-success';
    else if (b.status === 'Batal' || b.status === 'Cancelled') statusClass = 'badge-danger';

    return `
      <tr>
        <td style="font-family: monospace; font-size: 12px;">${b.id.substring(0, 10)}...</td>
        <td style="font-weight: 600; font-size: 13px;">${b.guest_name || 'Tamu'}</td>
        <td style="font-size: 13px;">${b.title}</td>
        <td style="font-weight: 600; color: var(--primary); font-size: 13px;">${formatCurrency(b.total)}</td>
        <td><span class="badge ${statusClass}" style="font-size: 10px; padding: 2px 6px;">${b.status}</span></td>
      </tr>
    `;
  }).join('');
}

// Filter Bookings/Transactions Table locally
function filterBookingsTable() {
  const query = document.getElementById('bookings-search').value.toLowerCase().trim();
  if (!query) {
    renderBookingsTable(allBookings);
    return;
  }

  const filtered = allBookings.filter(b => 
    b.id.toLowerCase().includes(query) || 
    b.title.toLowerCase().includes(query) || 
    (b.guest_name && b.guest_name.toLowerCase().includes(query)) ||
    (b.room_type && b.room_type.toLowerCase().includes(query))
  );

  renderBookingsTable(filtered);
}

// Update booking transaction status
async function updateBookingStatus(id, newStatus) {
  try {
    const response = await fetch(`${API_URL}/api/bookings/${id}/status`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ status: newStatus })
    });

    if (!response.ok) throw new Error('Failed to update booking status');

    showToast(`Status transaksi #${id.substring(0, 6)} diubah menjadi ${newStatus}`);
    await refreshData();
  } catch (err) {
    console.error('Error updating status:', err);
    showToast('Gagal memperbarui status transaksi', 'error');
  }
}

// Fetch push notification log/history
async function fetchNotifications() {
  try {
    const response = await fetch(`${API_URL}/api/notifications`);
    if (!response.ok) throw new Error('Failed to fetch notifications');
    const logs = await response.json();

    renderNotificationLog(logs);
  } catch (err) {
    console.error('Error fetching notifications log:', err);
  }
}

// Populate Notification Log UI
function renderNotificationLog(logs) {
  const container = document.getElementById('notification-log-list');
  if (logs.length === 0) {
    container.innerHTML = `<div class="empty-cell">Belum ada riwayat notifikasi terkirim</div>`;
    return;
  }

  container.innerHTML = logs.map(log => {
    let target = 'Semua Pengguna';
    if (log.user_id !== 'all') {
      const user = allUsers.find(u => u.uid === log.user_id);
      target = user ? user.name : `User UID: ${log.user_id.substring(0, 8)}...`;
    }

    return `
      <div class="log-item">
        <div class="log-item-header">
          <span class="log-type" style="color: var(--primary);">${log.type}</span>
          <span class="log-time">${formatDate(log.sent_at)}</span>
        </div>
        <div class="log-title">${log.title}</div>
        <div class="log-body">${log.body}</div>
        <div style="font-size: 11px; color: var(--text-muted); margin-top: 4px;">Target: <strong>${target}</strong></div>
      </div>
    `;
  }).join('');
}

// Send push notification via REST API (which triggers Firebase FCM and database write)
async function sendNotification(event) {
  event.preventDefault();
  
  const submitBtn = document.getElementById('notif-submit-btn');
  const origBtnHTML = submitBtn.innerHTML;

  // Set loading state
  submitBtn.disabled = true;
  submitBtn.innerHTML = `<span class="material-icons-round" style="animation: spin 1s linear infinite;">sync</span> Mengirim...`;

  const userId = document.getElementById('notif-user').value;
  const title = document.getElementById('notif-title').value.trim();
  const type = document.getElementById('notif-type').value;
  const body = document.getElementById('notif-body').value.trim();

  try {
    const response = await fetch(`${API_URL}/api/notifications`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ userId, title, body, type })
    });

    if (!response.ok) throw new Error('Failed to send notification');
    const result = await response.json();

    showToast(`Pemberitahuan terproses! Status FCM: ${result.fcmStatus}`);
    
    // Reset form
    document.getElementById('notif-title').value = '';
    document.getElementById('notif-body').value = '';

    await refreshData();
  } catch (err) {
    console.error('Error sending notification:', err);
    showToast('Gagal mengirimkan push notifikasi', 'error');
  } finally {
    submitBtn.disabled = false;
    submitBtn.innerHTML = origBtnHTML;
  }
}

// Add spinning keyframe styles to the document dynamically for loading spinner
const style = document.createElement('style');
style.textContent = `
  @keyframes spin {
    from { transform: rotate(0deg); }
    to { transform: rotate(360deg); }
  }
`;
document.head.appendChild(style);
