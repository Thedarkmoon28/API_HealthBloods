package org.lasalle.controller;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
import org.lasalle.model.ErrorAplicacion;
class CodigoBarrasTest {
 @Test void aceptaCodigosInternosYNumericos(){
  assertEquals("POSH-852583",ProductoController.validarCodigo("POSH-852583"));
  assertEquals("0012345678905",ProductoController.validarCodigo("0012345678905"));
 }
 @Test void rechazaValoresInvalidos(){
  for(Object value:new Object[]{null,"",852583," POSH-852583","POSH-852583 ","A/B","a".repeat(65)})
   assertThrows(ErrorAplicacion.class,()->ProductoController.validarCodigo(value));
 }
}
