const CYCLES = [
    { code: 'LIC',  label: 'Licence',             filieres: 4, groupes: 9, etudiants: 98 },
    { code: 'PREP', label: 'Cycle Préparatoire',  filieres: 1, groupes: 3, etudiants: 38 },
    { code: 'ING',  label: 'Cycle Ingénieur',     filieres: 2, groupes: 3, etudiants: 30 },
    { code: 'MAST', label: 'Master',              filieres: 1, groupes: 2, etudiants: 24 }
];

const FILIERES = [
    { code: 'LSI',      cycle: 'Licence',            dept: 'Informatique',     etudiants: 62 },
    { code: 'MPI',      cycle: 'Cycle Préparatoire', dept: 'Sciences de Base', etudiants: 38 },
    { code: 'ING_GL',   cycle: 'Cycle Ingénieur',    dept: 'Informatique',     etudiants: 22 },
    { code: 'MAST_IS',  cycle: 'Master',             dept: 'Informatique',     etudiants: 24 },
    { code: 'EEA',      cycle: 'Licence',            dept: 'Génie Électrique', etudiants: 18 },
    { code: 'GM',       cycle: 'Licence',            dept: 'Génie Mécanique',  etudiants: 10 },
    { code: 'ENRG',     cycle: 'Licence',            dept: 'Énergétique',      etudiants: 8 },
    { code: 'ING_MECA', cycle: 'Cycle Ingénieur',    dept: 'Génie Mécanique',  etudiants: 8 }
];

const ENSEIGNANTS = [
    { id: 1, nom: 'HADDAD Omar',     type: 'PERMANENT', max: 14 },
    { id: 2, nom: 'BEN SALEM Amira', type: 'PERMANENT', max: 12 },
    { id: 3, nom: 'TRABELSI Mehdi',  type: 'PERMANENT', max: 14 },
    { id: 4, nom: 'GHARBI Salma',    type: 'PERMANENT', max: 12 },
    { id: 5, nom: 'KHELIFI Walid',   type: 'VACATAIRE', max: 10 },
    { id: 6, nom: 'MANSOURI Ines',   type: 'PERMANENT', max: 14 },
    { id: 8, nom: 'JAZIRI Nour',     type: 'PERMANENT', max: 14 },
    { id: 9, nom: 'SAIDI Hichem',    type: 'VACATAIRE', max: 8  }
];

const SALLES = [
    { id: 1,  code: 'AMPHI-A',     type: 'AMPHI',      cap: 150 },
    { id: 2,  code: 'AMPHI-B',     type: 'AMPHI',      cap: 120 },
    { id: 3,  code: 'S-101',       type: 'ORDINAIRE',  cap: 35  },
    { id: 5,  code: 'S-103',       type: 'ORDINAIRE',  cap: 30  },
    { id: 7,  code: 'LABO-INFO-1', type: 'LABO_INFO',  cap: 25  },
    { id: 8,  code: 'LABO-INFO-2', type: 'LABO_INFO',  cap: 25  },
    { id: 9,  code: 'LABO-INFO-3', type: 'LABO_INFO',  cap: 22  },
    { id: 10, code: 'LABO-RESEAU', type: 'SALLE_SPEC', cap: 24  },
    { id: 11, code: 'LABO-ELEC-1', type: 'SALLE_SPEC', cap: 22  }
];

const GROUPES = [
    { id: 1,  code: 'LSI-A1-G1',  niv: 1, eff: 22 },
    { id: 3,  code: 'LSI-A2-G1',  niv: 2, eff: 20 },
    { id: 4,  code: 'LSI-A2-G2',  niv: 2, eff: 20 },
    { id: 6,  code: 'EEA-A1-G1',  niv: 4, eff: 20 },
    { id: 16, code: 'M1-IS-G1',   niv: 13, eff: 18 }
];

const NIVEAUX = [
    { id: 1, code: 'LSI-A1', eff: 44 },
    { id: 2, code: 'LSI-A2', eff: 40 },
    { id: 3, code: 'LSI-A3', eff: 18 },
    { id: 8, code: 'MPI-1',  eff: 50 }
];

const MODULES = [
    { id: 1, code: '1306-BD',   nom: 'Ingénierie de Bases de Données', coeff: 3.0, h: 42 },
    { id: 3, code: '1302-SYS',  nom: "Systèmes d'Exploitation",        coeff: 2.5, h: 42 },
    { id: 4, code: '1303-RES',  nom: 'Réseaux Informatiques',          coeff: 2.5, h: 42 },
    { id: 5, code: '1304-WEB',  nom: 'Développement Web Avancé',       coeff: 2.0, h: 35 }
];

let SEANCES = [
    { id: 1, jour: 'LUNDI',    hd: 510, hf: 600, type: 'CM', mod: '1306-BD',  ensId: 1, salleId: 1,  grpId: null, nivId: 2,  fil: 'LSI' },
    { id: 2, jour: 'LUNDI',    hd: 615, hf: 705, type: 'TD', mod: '1306-BD',  ensId: 1, salleId: 3,  grpId: 3,    nivId: null, fil: 'LSI' },
    { id: 3, jour: 'MARDI',    hd: 510, hf: 600, type: 'TP', mod: '1306-BD',  ensId: 1, salleId: 7,  grpId: 3,    nivId: null, fil: 'LSI' },
    { id: 4, jour: 'MARDI',    hd: 615, hf: 705, type: 'TP', mod: '1306-BD',  ensId: 1, salleId: 7,  grpId: 4,    nivId: null, fil: 'LSI' },
    { id: 5, jour: 'MERCREDI', hd: 510, hf: 600, type: 'CM', mod: '1302-SYS', ensId: 3, salleId: 2,  grpId: null, nivId: 2,  fil: 'LSI' },
    { id: 6, jour: 'JEUDI',    hd: 510, hf: 600, type: 'TP', mod: '1303-RES', ensId: 3, salleId: 10, grpId: 3,    nivId: null, fil: 'LSI' },
    { id: 7, jour: 'VENDREDI', hd: 510, hf: 600, type: 'TP', mod: '1304-WEB', ensId: 5, salleId: 8,  grpId: 3,    nivId: null, fil: 'LSI' }
];

let AUDITS = [];
let currentRole = null;
let cycleChartInst = null;
let filChartInst = null;

function fmtTime(m) {
    return String(Math.floor(m / 60)).padStart(2, '0') + ':' + String(m % 60).padStart(2, '0');
}

function loginAs(role) {
    currentRole = role;
    document.getElementById('login-view').style.display = 'none';
    document.getElementById('app-view').style.display = 'block';

    const pill = document.getElementById('user-role-pill');
    pill.className = 'role-pill role-' + role.toLowerCase();
    pill.textContent = role;
    document.getElementById('role-title').textContent = role;

    const names = {
        ADMIN: 'Direction Scolarité ISSAT',
        ENSEIGNANT: 'Dr. Omar HADDAD',
        ETUDIANT: 'Yassin BEN YASSINE (LSI-A2-G1)'
    };
    document.getElementById('user-name').textContent = names[role];

    const isAdmin = role === 'ADMIN';
    document.getElementById('nav-seances').style.display = isAdmin ? 'inline-block' : 'none';
    document.getElementById('btn-go-plan').style.display = isAdmin ? 'inline-block' : 'none';

    showTab('dashboard');
    renderDashboard();
    initForms();
}

function logout() {
    currentRole = null;
    document.getElementById('app-view').style.display = 'none';
    document.getElementById('login-view').style.display = 'flex';
}

function showTab(tab) {
    ['dashboard', 'planning', 'seances'].forEach(t => {
        document.getElementById('tab-' + t).style.display = (t === tab) ? 'block' : 'none';
        const nav = document.getElementById('nav-' + t);
        if (nav) nav.classList.toggle('active', t === tab);
    });
    if (tab === 'planning') {
        if (currentRole === 'ETUDIANT') {
            document.getElementById('filter-by').value = 'groupe';
            updateFilterOptions('3');
        } else if (currentRole === 'ENSEIGNANT') {
            document.getElementById('filter-by').value = 'ens';
            updateFilterOptions('1');
        } else {
            document.getElementById('filter-by').value = 'all';
            updateFilterOptions();
        }
    }
}

function renderDashboard() {
    document.getElementById('kpi-seances').textContent = SEANCES.length + ' séances planifiées';
    document.getElementById('tbl-cycles').innerHTML =
        '<thead><tr><th>Cycle</th><th>Filières</th><th>Groupes</th><th>Étudiants</th></tr></thead><tbody>' +
        CYCLES.map(c => `<tr><td><strong>${c.label}</strong></td><td>${c.filieres}</td><td>${c.groupes}</td><td><span class="badge">${c.etudiants}</span></td></tr>`).join('') +
        '</tbody>';

    document.getElementById('tbl-filieres').innerHTML =
        '<thead><tr><th>Section</th><th>Cycle</th><th>Département</th><th>Étudiants</th></tr></thead><tbody>' +
        FILIERES.map(f => `<tr><td><strong>${f.code}</strong></td><td>${f.cycle}</td><td>${f.dept}</td><td><span class="badge">${f.etudiants}</span></td></tr>`).join('') +
        '</tbody>';

    if (cycleChartInst) cycleChartInst.destroy();
    cycleChartInst = new Chart(document.getElementById('cycleChart'), {
        type: 'doughnut',
        data: { labels: CYCLES.map(c => c.label), datasets: [{ data: CYCLES.map(c => c.etudiants), backgroundColor: ['#1d4ed8', '#0ea5e9', '#10b981', '#8b5cf6'] }] },
        options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'bottom' } } }
    });

    if (filChartInst) filChartInst.destroy();
    filChartInst = new Chart(document.getElementById('filiereChart'), {
        type: 'bar',
        data: { labels: FILIERES.map(f => f.code), datasets: [{ label: 'Étudiants', data: FILIERES.map(f => f.etudiants), backgroundColor: '#1d4ed8', borderRadius: 6 }] },
        options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true } } }
    });

    const panel = document.getElementById('role-specific-panel');
    if (currentRole === 'ADMIN') {
        panel.innerHTML = '<h2>Charge horaire des Enseignants (<code>fn_charge_horaire_ens</code>)</h2>' +
            '<table class="data-table compact"><thead><tr><th>Enseignant</th><th>Statut</th><th>Séances</th><th>Charge / Max</th></tr></thead><tbody>' +
            ENSEIGNANTS.map(e => {
                const sList = SEANCES.filter(s => s.ensId === e.id);
                const hrs = sList.reduce((acc, s) => acc + (s.hf - s.hd) / 60, 0);
                return `<tr><td>${e.nom}</td><td>${e.type}</td><td>${sList.length}</td><td><strong>${hrs}h</strong> / ${e.max}h</td></tr>`;
            }).join('') + '</tbody></table>';
    } else if (currentRole === 'ENSEIGNANT') {
        const my = SEANCES.filter(s => s.ensId === 1);
        const hrs = my.reduce((acc, s) => acc + (s.hf - s.hd) / 60, 0);
        panel.innerHTML = `<h2>Mon Espace Enseignant — Dr. Omar HADDAD</h2><p>Charge actuelle : <strong>${hrs}h</strong> / 14h max &bull; <strong>${my.length} séances</strong> cette semaine.</p>`;
    } else {
        panel.innerHTML = '<h2>Mon Espace Étudiant — LSI-A2-G1</h2><p>Modules du semestre :</p>' +
            '<table class="data-table compact"><thead><tr><th>Code</th><th>Module</th><th>Coeff.</th><th>Total (PL/SQL)</th></tr></thead><tbody>' +
            MODULES.map(m => `<tr><td><code>${m.code}</code></td><td>${m.nom}</td><td>${m.coeff}</td><td><strong>${m.h}h</strong></td></tr>`).join('') + '</tbody></table>';
    }
}

function updateFilterOptions(preselect = '') {
    const by = document.getElementById('filter-by').value;
    const wrap = document.getElementById('filter-val-wrap');
    const sel = document.getElementById('filter-val');
    if (by === 'all') { wrap.style.display = 'none'; renderPlanning(); return; }
    wrap.style.display = 'block';
    let opts = [];
    if (by === 'groupe') opts = GROUPES.map(g => [g.id, g.code]);
    if (by === 'ens') opts = ENSEIGNANTS.map(e => [e.id, e.nom]);
    if (by === 'salle') opts = SALLES.map(s => [s.id, `${s.code} (${s.type})`]);
    if (by === 'filiere') opts = FILIERES.map(f => [f.code, f.code]);
    sel.innerHTML = '<option value="">-- Choisir --</option>' + opts.map(o => `<option value="${o[0]}">${o[1]}</option>`).join('');
    if (preselect) sel.value = preselect;
    renderPlanning();
}

function renderPlanning() {
    const by = document.getElementById('filter-by').value;
    const val = document.getElementById('filter-val').value;
    let list = SEANCES.slice();
    if (by === 'groupe' && val) {
        const g = GROUPES.find(x => x.id == val);
        list = list.filter(s => s.grpId == val || (s.type === 'CM' && g && s.nivId === g.niv));
    } else if (by === 'ens' && val) list = list.filter(s => s.ensId == val);
    else if (by === 'salle' && val) list = list.filter(s => s.salleId == val);
    else if (by === 'filiere' && val) list = list.filter(s => s.fil === val);

    document.getElementById('tbl-planning').innerHTML =
        '<thead><tr><th>Jour</th><th>Horaire</th><th>Type</th><th>Module</th><th>Enseignant</th><th>Cible</th><th>Salle</th></tr></thead><tbody>' +
        list.map(s => {
            const ens = ENSEIGNANTS.find(e => e.id === s.ensId)?.nom || '';
            const sal = SALLES.find(x => x.id === s.salleId)?.code || '';
            const cible = s.grpId ? GROUPES.find(g => g.id === s.grpId)?.code : (NIVEAUX.find(n => n.id === s.nivId)?.code + ' (Promo)');
            return `<tr><td><strong>${s.jour}</strong></td><td>${fmtTime(s.hd)} - ${fmtTime(s.hf)}</td><td><span class="badge">${s.type}</span></td><td><code>${s.mod}</code></td><td>${ens}</td><td>${cible}</td><td>${sal}</td></tr>`;
        }).join('') + '</tbody>';
}

function initForms() {
    document.getElementById('f-mod').innerHTML = MODULES.map(m => `<option value="${m.code}">${m.code} - ${m.nom}</option>`).join('');
    document.getElementById('f-ens').innerHTML = ENSEIGNANTS.map(e => `<option value="${e.id}">${e.nom}</option>`).join('');
    document.getElementById('f-salle').innerHTML = SALLES.map(s => `<option value="${s.id}">${s.code} [${s.type}, ${s.cap}p]</option>`).join('');
    document.getElementById('f-grp').innerHTML = GROUPES.map(g => `<option value="${g.id}">${g.code} (${g.eff}p)</option>`).join('');
    document.getElementById('f-niv').innerHTML = NIVEAUX.map(n => `<option value="${n.id}">${n.code} (${n.eff}p)</option>`).join('');
    renderAudits();
}

function toggleFormTarget() {
    const t = document.getElementById('f-type').value;
    document.getElementById('f-grp-wrap').style.display = t === 'CM' ? 'none' : 'block';
    document.getElementById('f-niv-wrap').style.display = t === 'CM' ? 'block' : 'none';
}

function addSeance(e) {
    e.preventDefault();
    const mod = document.getElementById('f-mod').value;
    const type = document.getElementById('f-type').value;
    const ensId = Number(document.getElementById('f-ens').value);
    const salleId = Number(document.getElementById('f-salle').value);
    const grpId = type === 'CM' ? null : Number(document.getElementById('f-grp').value);
    const nivId = type === 'CM' ? Number(document.getElementById('f-niv').value) : null;
    const jour = document.getElementById('f-jour').value;
    const [hd, hf] = document.getElementById('f-slot').value.split('-').map(Number);

    const salle = SALLES.find(s => s.id === salleId);
    const eff = type === 'CM' ? NIVEAUX.find(n => n.id === nivId).eff : GROUPES.find(g => g.id === grpId).eff;

    let err = null;
    if (SEANCES.some(s => s.jour === jour && s.hd < hf && s.hf > hd && s.ensId === ensId)) {
        err = 'ORA-20001 : Conflit enseignant — cet enseignant a déjà une séance sur ce créneau.';
    } else if (SEANCES.some(s => s.jour === jour && s.hd < hf && s.hf > hd && s.salleId === salleId)) {
        err = 'ORA-20002 : Conflit salle — cette salle est déjà réservée sur ce créneau.';
    } else if (SEANCES.some(s => s.jour === jour && s.hd < hf && s.hf > hd && ((grpId && s.grpId === grpId) || (nivId && s.nivId === nivId)))) {
        err = 'ORA-20003 : Conflit groupe — ce groupe ou cette promotion a déjà une séance sur ce créneau.';
    } else if (salle.cap < eff) {
        err = `ORA-20004 : Capacité insuffisante — ${salle.code} (${salle.cap} places) < effectif (${eff}).`;
    } else if (type === 'TP' && !['LABO_INFO', 'SALLE_SPEC'].includes(salle.type)) {
        err = 'ORA-20005 : Type de salle inadapté — un TP doit être planifié dans un laboratoire ou une salle spécialisée.';
    } else if (type === 'CM' && ['LABO_INFO', 'SALLE_SPEC'].includes(salle.type)) {
        err = 'ORA-20006 : Type de salle inadapté — un CM doit avoir lieu en amphithéâtre ou salle ordinaire.';
    }

    const fb = document.getElementById('plsql-feedback');
    if (err) {
        fb.innerHTML = `<div class="alert alert-error"><strong>Blocage Trigger PL/SQL :</strong> ${err}</div>`;
        return;
    }

    const newId = SEANCES.length + 1;
    SEANCES.push({ id: newId, jour, hd, hf, type, mod, ensId, salleId, grpId, nivId, fil: 'LSI' });
    AUDITS.unshift({ id: newId, action: 'INSERT', details: `${type} ${mod} (${salle.code}) ${jour} ${fmtTime(hd)}-${fmtTime(hf)}` });
    fb.innerHTML = `<div class="alert alert-success">Séance #${newId} ajoutée avec succès via PL/SQL (tous les contrôles d'intégrité validés).</div>`;
    renderAudits();
    renderDashboard();
}

function renderAudits() {
    document.getElementById('tbl-audit').innerHTML =
        '<thead><tr><th>Action</th><th>Séance</th><th>Détails</th></tr></thead><tbody>' +
        (AUDITS.length ? AUDITS.map(a => `<tr><td><span class="badge">${a.action}</span></td><td>#${a.id}</td><td>${a.details}</td></tr>`).join('')
            : '<tr><td colspan="3" class="muted">Ajoutez une séance pour voir la trace du trigger d\'audit.</td></tr>') + '</tbody>';
}
