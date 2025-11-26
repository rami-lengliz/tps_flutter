package org.isetn.repository;

import org.isetn.entities.Absence;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AbsenceRepository extends JpaRepository<Absence, Integer> {
    List<Absence> findByNce(Integer nce);
    List<Absence> findByCodMat(String codMat);
    Absence findByNceAndCodMat(Integer nce, String codMat);
}
