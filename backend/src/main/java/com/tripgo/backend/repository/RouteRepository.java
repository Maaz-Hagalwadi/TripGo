package com.tripgo.backend.repository;

import com.tripgo.backend.model.entities.Operator;
import com.tripgo.backend.model.entities.Route;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface RouteRepository extends JpaRepository<Route, UUID> {
    List<Route> findByOperator(Operator operator);
    long countByOperator(Operator operator);
    Optional<Route> findByOperatorAndOriginAndDestination(Operator operator, String origin, String destination);

    @Query(value = """
        SELECT city
        FROM (
            SELECT TRIM(r.origin)      AS city, COUNT(*) AS w FROM routes r
              WHERE r.origin      IS NOT NULL AND TRIM(r.origin)      <> '' GROUP BY TRIM(r.origin)
            UNION ALL
            SELECT TRIM(r.destination) AS city, COUNT(*) AS w FROM routes r
              WHERE r.destination IS NOT NULL AND TRIM(r.destination) <> '' GROUP BY TRIM(r.destination)
            UNION ALL
            SELECT TRIM(rs.from_stop)  AS city, 0        AS w FROM route_segments rs
              WHERE rs.from_stop  IS NOT NULL AND TRIM(rs.from_stop)  <> ''
            UNION ALL
            SELECT TRIM(rs.to_stop)    AS city, 0        AS w FROM route_segments rs
              WHERE rs.to_stop    IS NOT NULL AND TRIM(rs.to_stop)    <> ''
        ) all_cities
        GROUP BY city
        ORDER BY SUM(w) DESC, city
        """, nativeQuery = true)
    List<String> findAllDistinctCities();

    @Query(value = """
        SELECT DISTINCT TRIM(r.origin) AS origin, TRIM(r.destination) AS destination
        FROM routes r
        WHERE r.origin IS NOT NULL AND TRIM(r.origin) <> ''
          AND r.destination IS NOT NULL AND TRIM(r.destination) <> ''
        ORDER BY origin, destination
        """, nativeQuery = true)
    List<Object[]> findAllDistinctRoutePairs();
}
