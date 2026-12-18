async function loadData(url) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Failed to load ${url}: ${res.status}`);
  return res.json();
}

function renderSummary(data) {
  const container = document.getElementById('summary-grid');
  container.innerHTML = data.map(item => `
    <div class="summary-card">
      <div class="years">${item.years}</div>
      <h3>${item.title}</h3>
      <p>${item.description}</p>
    </div>
  `).join('');
}

function renderSkills(data) {
  const container = document.getElementById('skills-row');
  container.innerHTML = data.map(item =>
    `<span class="pill${item.ai ? ' ai' : ''}">${item.label}</span>`
  ).join('');
}

function renderCareer(data) {
  const tbody = document.getElementById('career-tbody');
  tbody.innerHTML = data.map(item => `
    <tr>
      <td class="col-period">${item.period}</td>
      <td class="col-role">
        <span class="proj-title">${item.title}</span>
        <span class="badge${item.badgeAi ? ' ai-badge' : ''}">${item.badge}</span>
      </td>
      <td class="col-detail">
        <ul class="compact">
          ${item.tasks.map(t => `<li>${t}</li>`).join('')}
        </ul>
      </td>
      <td class="col-tech">${item.tech.join('<br>')}</td>
    </tr>
  `).join('');
}

function renderWorks(data) {
  const container = document.getElementById('works-grid');
  container.innerHTML = data.map(item => `
    <div class="work-item">
      <div class="w-cat">${item.category}</div>
      <div class="w-title">${item.title}</div>
      <div class="w-desc">${item.description}</div>
    </div>
  `).join('');
}

async function init() {
  try {
    const [summary, skills, career, works] = await Promise.all([
      loadData('data/summary.json'),
      loadData('data/skills.json'),
      loadData('data/career.json'),
      loadData('data/works.json')
    ]);
    renderSummary(summary);
    renderSkills(skills);
    renderCareer(career);
    renderWorks(works);
  } catch (err) {
    console.error('データの読み込みに失敗しました:', err);
  }
}

document.addEventListener('DOMContentLoaded', init);
