class RefurbishmentStep {
  final String id;
  final String title;
  final String description;
  final String icon;
  bool isCompleted;

  RefurbishmentStep({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isCompleted = false,
  });
}

class RefurbishmentPhase {
  final String id;
  final String title;
  final String icon;
  final List<RefurbishmentStep> steps;

  RefurbishmentPhase({
    required this.id,
    required this.title,
    required this.icon,
    required this.steps,
  });

  bool get isComplete => steps.every((step) => step.isCompleted);
  
  int get completedStepsCount => steps.where((s) => s.isCompleted).length;
  
  double get progressPercentage => steps.isEmpty ? 0 : completedStepsCount / steps.length;
}

class RefurbishmentChecklist {
  final List<RefurbishmentPhase> phases;
  
  RefurbishmentChecklist({required this.phases});
  
  bool get isComplete => phases.every((phase) => phase.isComplete);
  
  double get progressPercentage {
    if (phases.isEmpty) return 0;
    final totalSteps = phases.fold<int>(0, (sum, phase) => sum + phase.steps.length);
    final completedSteps = phases.fold<int>(0, (sum, phase) => 
      sum + phase.steps.where((s) => s.isCompleted).length);
    return completedSteps / totalSteps;
  }
  
  int get completedStepsCount => phases.fold<int>(0, (sum, phase) => 
    sum + phase.steps.where((s) => s.isCompleted).length);
  
  int get totalStepsCount => phases.fold<int>(0, (sum, phase) => sum + phase.steps.length);
  
  factory RefurbishmentChecklist.defaultChecklist() {
    return RefurbishmentChecklist(
      phases: [
        RefurbishmentPhase(
          id: 'phase_1',
          title: 'Fase 1: Movimiento y Clasificación Inicial',
          icon: '🚚',
          steps: [
            RefurbishmentStep(
              id: 'step_1_1',
              title: 'Inspección de Seguridad EPI',
              description: 'Asegúrate de llevar guantes dieléctricos, calzado de seguridad y gafas de protección. Los paneles pueden generar tensión incluso estando desconectados.',
              icon: '🧤',
            ),
            RefurbishmentStep(
              id: 'step_1_2',
              title: 'Traslado a Zona de Reacondicionamiento',
              description: 'Mueve el panel utilizando ventosas industriales de succión o carros de transporte acolchados. Nunca arrastres el panel ni lo levantes por los cables de la caja de conexiones.',
              icon: '🏗️',
            ),
            RefurbishmentStep(
              id: 'step_1_3',
              title: 'Posicionamiento en Banco de Trabajo',
              description: 'Coloca el panel en una mesa de trabajo nivelada con superficie de goma o fieltro para evitar rayaduras en el vidrio o el marco de aluminio.',
              icon: '🔧',
            ),
          ],
        ),
        RefurbishmentPhase(
          id: 'phase_2',
          title: 'Fase 2: Evaluación y Limpieza Técnica',
          icon: '🧹',
          steps: [
            RefurbishmentStep(
              id: 'step_2_1',
              title: 'Limpieza Profunda del Vidrio',
              description: 'Utiliza agua desionizada y un cepillo de cerdas suaves o esponja de microfibra. Elimina restos de cal, excrementos de aves o polvo industrial. No uses químicos abrasivos.',
              icon: '💧',
            ),
            RefurbishmentStep(
              id: 'step_2_2',
              title: 'Inspección Visual de Microfisuras',
              description: 'Revisa el panel en busca de delaminación (burbujas de aire), grietas en el vidrio o manchas de quemaduras. Si es posible, usa cámara termográfica para detectar celdas defectuosas.',
              icon: '🔍',
            ),
            RefurbishmentStep(
              id: 'step_2_3',
              title: 'Limpieza del Marco y Drenajes',
              description: 'Limpia el marco de aluminio y asegúrate de que los orificios de drenaje no estén obstruidos, evitando acumulación de humedad y corrosión.',
              icon: '🪥',
            ),
          ],
        ),
        RefurbishmentPhase(
          id: 'phase_3',
          title: 'Fase 3: Mantenimiento Eléctrico y Reparación',
          icon: '⚡',
          steps: [
            RefurbishmentStep(
              id: 'step_3_1',
              title: 'Revisión de Caja de Conexiones',
              description: 'Abre la caja de conexiones (si es accesible) y verifica que los diodos de derivación (bypass) funcionen correctamente. Reemplaza los diodos si presentan signos de sobrecalentamiento.',
              icon: '📦',
            ),
            RefurbishmentStep(
              id: 'step_3_2',
              title: 'Saneamiento de Cableado y Conectores',
              description: 'Si los cables están endurecidos o los conectores MC4 están dañados, corta el tramo afectado, pela el cable y crimpa conectores nuevos de alta calidad (IP68).',
              icon: '🔌',
            ),
            RefurbishmentStep(
              id: 'step_3_3',
              title: 'Sellado de Capa Posterior (Backsheet)',
              description: 'Si la lámina trasera presenta rasguños leves, aplica cinta de reparación técnica o sellador de silicona neutra especial para paneles solares.',
              icon: '🛡️',
            ),
          ],
        ),
        RefurbishmentPhase(
          id: 'phase_4',
          title: 'Fase 4: Pruebas de Calidad y Etiquetado',
          icon: '✅',
          steps: [
            RefurbishmentStep(
              id: 'step_4_1',
              title: 'Prueba de Rendimiento (Flash Test)',
              description: 'Mide el voltaje de circuito abierto (Voc) y la corriente de cortocircuito (Isc) bajo condiciones de luz controladas. Compara los resultados con la ficha técnica original.',
              icon: '⚡',
            ),
            RefurbishmentStep(
              id: 'step_4_2',
              title: 'Etiquetado de Certificación',
              description: 'Coloca una etiqueta adhesiva resistente a la intemperie con: fecha de reacondicionamiento, potencia medida, número de serie y código QR de trazabilidad.',
              icon: '🏷️',
            ),
            RefurbishmentStep(
              id: 'step_4_3',
              title: 'Registro en Sistema de Inventario',
              description: 'Actualiza el estado del panel en el sistema digital, registrando todas las reparaciones realizadas y los resultados de las pruebas.',
              icon: '📝',
            ),
          ],
        ),
      ],
    );
  }
}
