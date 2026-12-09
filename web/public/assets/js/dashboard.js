document.addEventListener('DOMContentLoaded', () => {
    const cycleCtx = document.getElementById('cycleChart');
    if (cycleCtx && typeof cycleLabels !== 'undefined') {
        new Chart(cycleCtx, {
            type: 'doughnut',
            data: {
                labels: cycleLabels,
                datasets: [{
                    data: cycleData,
                    backgroundColor: ['#1d4ed8', '#0ea5e9', '#10b981', '#8b5cf6']
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { position: 'bottom' } }
            }
        });
    }

    const filCtx = document.getElementById('filiereChart');
    if (filCtx && typeof filLabels !== 'undefined') {
        new Chart(filCtx, {
            type: 'bar',
            data: {
                labels: filLabels,
                datasets: [{
                    label: 'Etudiants',
                    data: filData,
                    backgroundColor: '#1d4ed8',
                    borderRadius: 6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true } }
            }
        });
    }
});
