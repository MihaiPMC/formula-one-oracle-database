-- Driver standings by season.
SELECT s.an AS season, d.nume AS driver, SUM(r.puncte) AS points
FROM rezultat r
JOIN sofer d ON d.id_sofer = r.id_sofer
JOIN grand_prix gp ON gp.id_gp = r.id_gp
JOIN sezon s ON s.id_sezon = gp.id_sezon
GROUP BY s.an, d.nume
ORDER BY season, points DESC, driver;

-- Team results use the car entered in each race.
SELECT e.nume AS team, SUM(r.puncte) AS points
FROM rezultat r
JOIN masina m ON m.id_masina = r.id_masina
JOIN echipa e ON e.id_echipa = m.id_echipa
GROUP BY e.nume
ORDER BY points DESC, team;

-- Sponsorship and driver contracts for North Racing.
BEGIN
    pkg_management_f1.generare_raport_echipa(1, 1);
END;
/
