package org.isetn.entities;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.util.Date;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Absence {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    
    @Column(name = "cod_mat")
    private String codMat;
    
    @Column(name = "nce")
    private Integer nce;
    
    @Column(name = "date_a")
    private Date dateA;
    
    @Column(name = "nha")
    private Float nha; // Nombre d'heures d'absence
}
