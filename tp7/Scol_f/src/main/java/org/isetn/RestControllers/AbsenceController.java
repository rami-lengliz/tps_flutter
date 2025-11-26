package org.isetn.RestControllers;

import org.isetn.entities.Absence;
import org.isetn.repository.AbsenceRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/absences")
public class AbsenceController {
    
    @Autowired
    private AbsenceRepository absenceRepository;
    
    @GetMapping
    public List<Absence> getAllAbsences() {
        return absenceRepository.findAll();
    }
    
    @GetMapping("/student/{nce}")
    public List<Absence> getAbsencesByStudent(@PathVariable Integer nce) {
        return absenceRepository.findByNce(nce);
    }
    
    @GetMapping("/subject/{codMat}")
    public List<Absence> getAbsencesBySubject(@PathVariable String codMat) {
        return absenceRepository.findByCodMat(codMat);
    }
    
    @PostMapping
    public Absence createAbsence(@RequestBody Absence absence) {
        return absenceRepository.save(absence);
    }
    
    @DeleteMapping("/{id}")
    public void deleteAbsence(@PathVariable Integer id) {
        absenceRepository.deleteById(id);
    }
}
