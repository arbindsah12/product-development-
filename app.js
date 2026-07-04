// Configuration
const STORAGE_KEY = "aiSolutionsInquiries";
const ADMIN_USER = "admin";
const ADMIN_PASSWORD = "ai2026";

// Detect if running from file:// protocol and construct proper API base URL
const API_BASE = (() => {
  if (location.protocol === "file:") {
    return "http://localhost/files-mentioned-by-the-user-cet333/";
  }
  const path = location.pathname.replace(/\/[^/]*$/, "/");
  return `${location.origin}${path}`;
})();

const API = {
  submit: `${API_BASE}api/submit_inquiry.php`,
  list: `${API_BASE}api/get_inquiries.php`,
  clear: `${API_BASE}api/clear_inquiries.php`
};

// Utility functions
function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

function formatDate(value) {
  return new Intl.DateTimeFormat("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit"
  }).format(new Date(value));
}

// API request wrapper
async function apiRequest(url, options = {}) {
  const response = await fetch(url, {
    headers: {
      "Content-Type": "application/json",
      ...(options.headers || {})
    },
    ...options
  });

  const text = await response.text();

  if (!response.ok) {
    let message = `HTTP ${response.status}: ${response.statusText}`;
    try {
      const payload = JSON.parse(text);
      if (payload && payload.message) {
        message += ` - ${payload.message}`;
      }
    } catch {
      // ignore invalid JSON during error handling
    }
    throw new Error(message);
  }

  try {
    const payload = text ? JSON.parse(text) : {};
    if (payload.success === false) {
      throw new Error(payload.message || "Request failed.");
    }
    return payload;
  } catch (parseError) {
    console.error("Invalid JSON response from server:", text);
    throw new Error(
      "Invalid JSON response from server. Ensure the page is opened via XAMPP at http://localhost/... and that PHP is enabled."
    );
  }
}

// Inquiry operations
async function createInquiry(data) {
  return apiRequest(API.submit, {
    method: "POST",
    body: JSON.stringify(data)
  });
}

async function loadInquiries() {
  const payload = await apiRequest(API.list);
  return payload.inquiries || [];
}

async function clearStoredInquiries() {
  return apiRequest(API.clear, {
    method: "POST",
    body: "{}"
  });
}

// Navigation setup
function initNavigation() {
  const navToggle = document.querySelector(".nav-toggle");
  const mainNav = document.querySelector(".main-nav");
  if (!navToggle || !mainNav) return;

  navToggle.addEventListener("click", () => {
    const isOpen = mainNav.classList.toggle("open");
    navToggle.setAttribute("aria-expanded", String(isOpen));
  });

  mainNav.addEventListener("click", (event) => {
    if (event.target.matches("a")) {
      mainNav.classList.remove("open");
      navToggle.setAttribute("aria-expanded", "false");
    }
  });
}

// Contact form setup
function initContactForm() {
  const contactForm = document.querySelector("#contactForm");
  const formStatus = document.querySelector("#formStatus");
  if (location.protocol === 'file:') {
    if (formStatus) formStatus.textContent = 'Open the site via http://localhost/<folder> and start XAMPP Apache to enable the PHP API.';
    if (contactForm) {
      const submit = contactForm.querySelector('button[type="submit"]');
      if (submit) submit.disabled = true;
    }
    return;
  }
  if (!contactForm || !formStatus) return;

  contactForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const data = Object.fromEntries(new FormData(contactForm).entries());
    const error = validateInquiry(data);

    if (error) {
      formStatus.textContent = error;
      return;
    }

    formStatus.textContent = "Submitting inquiry...";

    try {
      await createInquiry(data);
      formStatus.textContent = "✓ Inquiry submitted successfully and saved to database.";
      contactForm.reset();
      setTimeout(() => {
        formStatus.textContent = "";
      }, 5000);
    } catch (error) {
      formStatus.textContent = `✗ Error: ${error.message}`;
      console.error("Submit error:", error);
    }
  });
}

function validateInquiry(data) {
  const requiredFields = ["name", "email", "phone", "company", "country", "jobTitle", "jobDetails"];
  const missing = requiredFields.filter((field) => !data[field] || !data[field].trim());
  const emailValid = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(data.email || "");
  const phoneValid = /^[0-9+\-\s()]{7,}$/.test(data.phone || "");

  if (missing.length) return "Please complete all required fields.";
  if (!emailValid) return "Please enter a valid email address.";
  if (!phoneValid) return "Please enter a valid phone number.";
  return "";
}

// Admin dashboard rendering
async function renderDashboard() {
  const inquiryTable = document.querySelector("#inquiryTable");
  
  try {
    const inquiries = await loadInquiries();
    const countries = new Set(inquiries.map((item) => item.country));
    const latest = inquiries[0];

    document.querySelector("#totalInquiries").textContent = inquiries.length;
    document.querySelector("#countryCount").textContent = countries.size;
    document.querySelector("#latestRequest").textContent = latest ? latest.jobTitle : "None";
    inquiryTable.innerHTML = "";

    if (!inquiries.length) {
      inquiryTable.innerHTML = '<tr><td colspan="8">No customer inquiries yet.</td></tr>';
      return;
    }

    inquiries.forEach((item) => {
      const row = document.createElement("tr");
      row.innerHTML = `
        <td>${escapeHtml(item.name)}</td>
        <td>${escapeHtml(item.email)}</td>
        <td>${escapeHtml(item.phone)}</td>
        <td>${escapeHtml(item.company)}</td>
        <td>${escapeHtml(item.country)}</td>
        <td>${escapeHtml(item.jobTitle)}</td>
        <td class="details-cell">${escapeHtml(item.jobDetails)}</td>
        <td>${formatDate(item.createdAt)}</td>
      `;
      inquiryTable.appendChild(row);
    });
  } catch (error) {
    inquiryTable.innerHTML = `<tr><td colspan="8">Error loading inquiries: ${escapeHtml(error.message)}</td></tr>`;
    console.error("Dashboard error:", error);
  }
}

// CSV export
function exportCsv() {
  const header = ["Name", "Email", "Phone", "Company", "Country", "Job Title", "Job Details", "Created At"];
  loadInquiries().then((inquiries) => {
    const rows = inquiries.map((item) => [
      item.name,
      item.email,
      item.phone,
      item.company,
      item.country,
      item.jobTitle,
      item.jobDetails,
      item.createdAt
    ]);
    const csv = [header, ...rows]
      .map((row) => row.map((cell) => `"${String(cell).replaceAll('"', '""')}"`).join(","))
      .join("\n");
    const blob = new Blob([csv], { type: "text/csv" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = "ai-solutions-inquiries.csv";
    link.click();
    URL.revokeObjectURL(url);
  }).catch(error => console.error("Export error:", error));
}

// Admin page setup (for admin.html)
function initAdminPage() {
  const adminLogin = document.querySelector("#adminLogin");
  const adminDashboard = document.querySelector("#adminDashboard");
  const adminLoginForm = document.querySelector("#adminLoginForm");
  const loginStatus = document.querySelector("#loginStatus");
  const exportButton = document.querySelector("#exportCsv");
  const clearButton = document.querySelector("#clearInquiries");

  if (!adminLoginForm) return;

  adminLoginForm.addEventListener("submit", (event) => {
    event.preventDefault();
    const username = document.querySelector("#adminUser").value.trim();
    const password = document.querySelector("#adminPassword").value;

    if (username === ADMIN_USER && password === ADMIN_PASSWORD) {
      adminLoginForm.reset();
      adminLogin.hidden = true;
      adminDashboard.hidden = false;
      renderDashboard();
    } else {
      loginStatus.textContent = "Invalid admin username or password.";
    }
  });

  if (exportButton) {
    exportButton.addEventListener("click", exportCsv);
  }

  if (clearButton) {
    clearButton.addEventListener("click", async () => {
      if (confirm("Clear all stored customer inquiries?")) {
        try {
          await clearStoredInquiries();
          renderDashboard();
        } catch (error) {
          alert("Error clearing inquiries: " + error.message);
        }
      }
    });
  }
}

// Admin dialog setup (for pages with embedded admin dialog)
function initAdminDialog() {
  const adminDialog = document.querySelector("#adminDialog");
  const adminLogin = document.querySelector("#adminLogin");
  const adminDashboard = document.querySelector("#adminDashboard");
  const adminLoginForm = document.querySelector("#adminLoginForm");
  const loginStatus = document.querySelector("#loginStatus");

  if (!adminDialog || !adminLoginForm) return;

  function openAdmin() {
    loginStatus.textContent = "";
    adminLogin.hidden = false;
    adminDashboard.hidden = true;
    adminDialog.showModal();
  }

  document.addEventListener("click", (event) => {
    if (event.target.closest("[data-open-admin]")) {
      openAdmin();
    }
    if (event.target.closest("[data-close-admin]")) {
      adminDialog.close();
    }
  });

  adminLoginForm.addEventListener("submit", (event) => {
    event.preventDefault();
    const username = document.querySelector("#adminUser").value.trim();
    const password = document.querySelector("#adminPassword").value;

    if (username === ADMIN_USER && password === ADMIN_PASSWORD) {
      adminLoginForm.reset();
      adminLogin.hidden = true;
      adminDashboard.hidden = false;
      renderDashboard();
    } else {
      loginStatus.textContent = "Invalid admin username or password.";
    }
  });

  const exportBtn = adminDashboard?.querySelector("#exportCsv");
  const clearBtn = adminDashboard?.querySelector("#clearInquiries");

  if (exportBtn) {
    exportBtn.addEventListener("click", exportCsv);
  }

  if (clearBtn) {
    clearBtn.addEventListener("click", async () => {
      if (confirm("Clear all stored customer inquiries?")) {
        try {
          await clearStoredInquiries();
          renderDashboard();
        } catch (error) {
          alert("Error clearing inquiries: " + error.message);
        }
      }
    });
  }
}

// Chat assistant
function initChat() {
  const chatToggle = document.querySelector(".chat-toggle");
  const chatPanel = document.querySelector(".chat-panel");
  const chatClose = document.querySelector(".chat-close");
  const chatMessages = document.querySelector("#chatMessages");
  const chatForm = document.querySelector("#chatForm");
  const chatInput = document.querySelector("#chatInput");

  if (!chatToggle || !chatForm) return;

  function addMessage(text, sender = "bot") {
    const message = document.createElement("div");
    message.className = `message ${sender}`;
    message.textContent = text;
    chatMessages.appendChild(message);
    chatMessages.scrollTop = chatMessages.scrollHeight;
  }

  chatToggle.addEventListener("click", () => {
    chatPanel.hidden = false;
    chatToggle.hidden = true;
    chatToggle.setAttribute("aria-expanded", "true");
    if (!chatMessages.children.length) {
      addMessage("Hello. I can answer questions about AI-Solutions services, demos, events, and more.");
    }
    chatInput.focus();
  });

  if (chatClose) {
    chatClose.addEventListener("click", () => {
      chatPanel.hidden = true;
      chatToggle.hidden = false;
      chatToggle.setAttribute("aria-expanded", "false");
    });
  }

  chatForm.addEventListener("submit", (event) => {
    event.preventDefault();
    const value = chatInput.value.trim();
    if (!value) return;
    addMessage(value, "user");
    chatInput.value = "";
    setTimeout(() => addMessage(getBotReply(value)), 220);
  });
}

function getBotReply(input) {
  const text = input.toLowerCase();
  if (text.includes("demo")) return "Request a demo on the Contact page with your job title and requirements.";
  if (text.includes("event")) return "Visit the Events page for upcoming and past events.";
  if (text.includes("service")) return "We offer AI virtual assistants and rapid prototyping. See Services page for details.";
  if (text.includes("price") || text.includes("cost")) return "Contact us with your requirements for a custom quote.";
  if (text.includes("contact")) return "Use the Contact page to submit your job requirements.";
  return "I can help with services, demos, events, and contact information. What would you like to know?";
}

// Main initialization
document.addEventListener("DOMContentLoaded", () => {
  initNavigation();
  initContactForm();
  
  // Check which page we're on
  if (document.querySelector("#adminPage")) {
    // Admin page
    initAdminPage();
  } else {
    // Regular pages with embedded admin dialog
    initAdminDialog();
  }
  
  initChat();
});

