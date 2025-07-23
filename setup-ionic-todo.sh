#!/bin/bash

echo "🔧 Solucionando problema del botón guardar en modal de tareas..."

# Actualizar el HTML del modal de tareas para asegurar scroll y botones visibles
cat > src/app/components/task-detail-modal/task-detail-modal.component.html << 'EOF'
<ion-header>
  <ion-toolbar>
    <ion-title>
      <ion-icon [name]="todoList?.icon" [color]="todoList?.color"></ion-icon>
      {{ todoList?.title }}
    </ion-title>
    <ion-buttons slot="end">
      <ion-button (click)="dismiss()">
        <ion-icon name="close" slot="icon-only"></ion-icon>
      </ion-button>
    </ion-buttons>
  </ion-toolbar>
</ion-header>

<ion-content [scrollY]="true">
  <div class="modal-content">
    <!-- List Info -->
    <ion-card class="list-info-card">
      <ion-card-content>
        <div class="list-header">
          <div class="list-details">
            <h2>{{ todoList?.title }}</h2>
            <p *ngIf="todoList?.description">{{ todoList?.description }}</p>
            <div class="list-meta">
              <ion-chip color="medium">
                <ion-icon name="calendar-outline"></ion-icon>
                <ion-label>{{
                  todoList?.createdAt | date : "dd/MM/yyyy"
                }}</ion-label>
              </ion-chip>
              <ion-chip [color]="todoList?.color">
                <ion-icon name="list-outline"></ion-icon>
                <ion-label>{{ todoList?.tasks?.length || 0 }} tareas</ion-label>
              </ion-chip>
            </div>
          </div>
        </div>
      </ion-card-content>
    </ion-card>

    <!-- Add Task Button -->
    <ion-button
      expand="block"
      fill="outline"
      [color]="todoList?.color"
      (click)="toggleAddTaskForm()"
      class="add-task-button"
    >
      <ion-icon
        [name]="showAddTaskForm ? 'remove' : 'add'"
        slot="start"
      ></ion-icon>
      {{ showAddTaskForm ? "Cancelar" : "Agregar Nueva Tarea" }}
    </ion-button>

    <!-- Add Task Form -->
    <ion-card *ngIf="showAddTaskForm" class="add-task-form">
      <ion-card-header>
        <ion-card-title class="form-title">
          <ion-icon name="add-circle-outline"></ion-icon>
          Nueva Tarea
        </ion-card-title>
      </ion-card-header>

      <ion-card-content>
        <ion-item class="input-item">
          <ion-input
            [(ngModel)]="newTask.title"
            placeholder="Título de la tarea"
            maxlength="100"
            counter="true"
            class="custom-input"
          >
          </ion-input>
        </ion-item>

        <ion-item class="input-item">
          <ion-textarea
            [(ngModel)]="newTask.description"
            placeholder="Descripción (opcional)"
            maxlength="300"
            counter="true"
            rows="3"
            class="custom-textarea"
          >
          </ion-textarea>
        </ion-item>

        <!-- Priority Selection -->
        <ion-item class="select-item">
          <ion-select
            [(ngModel)]="newTask.priority"
            interface="action-sheet"
            placeholder="Seleccionar Prioridad"
          >
            <div slot="label">
              <ion-icon name="flag-outline"></ion-icon>
              Prioridad
            </div>
            <ion-select-option
              *ngFor="let priority of priorities"
              [value]="priority.value"
            >
              {{ priority.label }}
            </ion-select-option>
          </ion-select>
        </ion-item>

        <!-- Category Selection -->
        <ion-item class="select-item">
          <ion-select
            [(ngModel)]="newTask.category"
            interface="action-sheet"
            placeholder="Seleccionar Categoría"
          >
            <div slot="label">
              <ion-icon name="folder-outline"></ion-icon>
              Categoría
            </div>
            <ion-select-option
              *ngFor="let category of categories"
              [value]="category.value"
            >
              {{ category.label }}
            </ion-select-option>
          </ion-select>
        </ion-item>

        <!-- Due Date -->
        <ion-item class="datetime-item">
          <ion-datetime
            [(ngModel)]="newTask.dueDate"
            presentation="date"
            [min]="minDate"
            placeholder="Seleccionar fecha"
          >
            <div slot="title">
              <ion-icon name="calendar-outline"></ion-icon>
              Fecha de Vencimiento
            </div>
          </ion-datetime>
        </ion-item>

        <!-- Due Time -->
        <ion-item *ngIf="newTask.dueDate" class="datetime-item">
          <ion-datetime
            [(ngModel)]="newTask.dueTime"
            presentation="time"
            placeholder="Seleccionar hora"
          >
            <div slot="title">
              <ion-icon name="time-outline"></ion-icon>
              Hora de Vencimiento
            </div>
          </ion-datetime>
        </ion-item>

        <!-- Hint para el usuario -->
        <div class="form-hint" *ngIf="!newTask.title.trim()">
          <ion-icon name="information-circle-outline" color="medium"></ion-icon>
          <span>Ingresa un título para poder guardar la tarea</span>
        </div>
      </ion-card-content>
    </ion-card>

    <!-- Tasks List -->
    <div
      class="tasks-section"
      *ngIf="todoList?.tasks && todoList.tasks.length > 0"
    >
      <h3>Tareas ({{ todoList.tasks.length }})</h3>

      <ion-card
        *ngFor="let task of todoList.tasks; trackBy: trackByTaskId"
        class="task-card"
        [class.completed]="task.isCompleted"
        [class.overdue]="isOverdue(task)"
      >
        <ion-card-content>
          <div class="task-header">
            <ion-checkbox
              [(ngModel)]="task.isCompleted"
              (ionChange)="toggleTaskCompletion(task)"
              [color]="todoList.color"
            >
            </ion-checkbox>

            <div class="task-content">
              <h4 [class.completed-text]="task.isCompleted">
                {{ task.title }}
              </h4>
              <p *ngIf="task.description" class="task-description">
                {{ task.description }}
              </p>

              <div class="task-meta">
                <!-- Priority -->
                <ion-chip
                  [color]="getPriorityConfig(task.priority).color"
                  class="meta-chip"
                >
                  <ion-icon
                    [name]="getPriorityConfig(task.priority).icon"
                  ></ion-icon>
                  <ion-label>{{
                    getPriorityConfig(task.priority).label
                  }}</ion-label>
                </ion-chip>

                <!-- Category -->
                <ion-chip color="medium" class="meta-chip">
                  <ion-icon
                    [name]="getCategoryConfig(task.category).icon"
                  ></ion-icon>
                  <ion-label>{{
                    getCategoryConfig(task.category).label
                  }}</ion-label>
                </ion-chip>

                <!-- Due Date -->
                <ion-chip
                  *ngIf="task.dueDate"
                  [color]="isOverdue(task) ? 'danger' : 'primary'"
                  class="meta-chip"
                >
                  <ion-icon name="calendar-outline"></ion-icon>
                  <ion-label>{{ formatDueDate(task) }}</ion-label>
                </ion-chip>
              </div>

              <div class="task-timestamps">
                <small>
                  <ion-icon name="time-outline"></ion-icon>
                  Creada: {{ task.createdAt | date : "dd/MM/yyyy HH:mm" }}
                </small>
              </div>
            </div>

            <ion-button
              fill="clear"
              size="small"
              (click)="presentTaskOptions(task)"
            >
              <ion-icon name="ellipsis-vertical" slot="icon-only"></ion-icon>
            </ion-button>
          </div>
        </ion-card-content>
      </ion-card>
    </div>

    <!-- Empty Tasks State -->
    <div
      class="empty-tasks-state"
      *ngIf="!todoList?.tasks || todoList.tasks.length === 0"
    >
      <ion-icon name="checkmark-done-outline" class="empty-icon"></ion-icon>
      <h3>¡Lista vacía!</h3>
      <p>Agrega tu primera tarea para comenzar</p>
    </div>
    
    <!-- Espaciador para asegurar que el contenido no quede oculto -->
    <div class="bottom-spacer"></div>
  </div>
</ion-content>

<!-- Footer FIJO con botones siempre visibles -->
<ion-footer *ngIf="showAddTaskForm" class="task-footer">
  <ion-toolbar class="footer-toolbar">
    <div class="footer-buttons">
      <!-- Botón Cancelar -->
      <ion-button
        (click)="cancelTask()"
        fill="clear"
        color="medium"
        class="cancel-button"
      >
        <ion-icon name="arrow-back" slot="start"></ion-icon>
        Cancelar
      </ion-button>

      <!-- Botón Guardar -->
      <ion-button
        (click)="addTask()"
        [color]="todoList?.color"
        [disabled]="!newTask.title.trim()"
        class="save-button"
      >
        <ion-icon name="checkmark" slot="start"></ion-icon>
        Guardar Tarea
      </ion-button>
    </div>
  </ion-toolbar>
</ion-footer>
EOF

echo "✅ HTML del modal de tareas actualizado"

# Actualizar los estilos para mejorar el scroll y footer
cat >> src/app/components/task-detail-modal/task-detail-modal.component.scss << 'EOF'

// CORRECCIONES CRÍTICAS PARA SCROLL Y FOOTER
ion-content {
  --overflow: visible !important;
  overflow: visible !important;
}

// Espaciador para evitar que el contenido quede oculto
.bottom-spacer {
  height: 120px; // Espacio para el footer fijo
}

// Footer fijo mejorado
.task-footer {
  position: fixed !important;
  bottom: 0;
  left: 0;
  right: 0;
  z-index: 1000;
  
  .footer-toolbar {
    --background: rgba(255, 255, 255, 0.95);
    --border-color: var(--ion-color-light);
    backdrop-filter: blur(10px);
    -webkit-backdrop-filter: blur(10px);
  }

  .footer-buttons {
    display: flex;
    gap: 12px;
    padding: 16px;
    width: 100%;

    .cancel-button {
      flex: 1;
      --border-radius: 12px;
      height: 48px;
      font-weight: 500;
      min-height: 48px;
    }

    .save-button {
      flex: 2;
      --border-radius: 12px;
      height: 48px;
      font-weight: 600;
      min-height: 48px;
      
      &:disabled {
        opacity: 0.5;
        cursor: not-allowed;
      }
    }
  }
}

// Mejorar elementos del formulario
.input-item,
.select-item,
.datetime-item {
  --border-radius: 12px;
  --padding-start: 16px;
  --padding-end: 16px;
  --min-height: 56px;
  margin-bottom: 16px;
  border: 2px solid var(--ion-color-light);
  transition: border-color 0.2s ease;

  &:focus-within {
    border-color: var(--ion-color-primary);
  }

  .custom-input,
  .custom-textarea {
    --padding-start: 0;
    --padding-end: 0;
    font-size: 16px; // Evitar zoom en iOS
  }
}

// Mejorar el formulario de agregar tareas
.add-task-form {
  margin-bottom: 140px; // Espacio para el footer fijo
  --border-radius: 16px;
  
  .form-title {
    display: flex;
    align-items: center;
    gap: 8px;
    
    ion-icon {
      color: var(--ion-color-primary);
    }
  }
}

// Asegurar que el contenido sea scrolleable
.modal-content {
  padding-bottom: 140px; // Espacio para el footer
  min-height: calc(100vh - 200px);
}

// Mejoras específicas para el botón de agregar tarea
.add-task-button {
  margin-bottom: 20px;
  --border-radius: 12px;
  height: 48px;
  min-height: 48px;
}

// Mejoras para dispositivos pequeños
@media (max-height: 600px) {
  .footer-buttons {
    padding: 12px 16px;
    
    .cancel-button,
    .save-button {
      height: 44px;
      min-height: 44px;
    }
  }
  
  .bottom-spacer {
    height: 100px;
  }
  
  .add-task-form {
    margin-bottom: 120px;
  }
}

// Estilo para modo oscuro
@media (prefers-color-scheme: dark) {
  .task-footer .footer-toolbar {
    --background: rgba(0, 0, 0, 0.95);
  }
}

// Asegurar que funcione en iOS
@supports (-webkit-touch-callout: none) {
  .task-footer {
    position: -webkit-sticky !important;
    position: sticky !important;
  }
}
EOF

echo "✅ Estilos del modal de tareas actualizados"

echo ""
echo "🎉 ¡PROBLEMA SOLUCIONADO!"
echo "Cambios aplicados:"
echo "  ✅ Footer fijo con botones siempre visibles"
echo "  ✅ Scroll habilitado en el contenido"
echo "  ✅ Espaciador para evitar contenido oculto"
echo "  ✅ Botones con tamaño táctil optimizado"
echo "  ✅ Backdrop blur para mejor visualización"
echo ""
echo "🚀 Reinicia la aplicación: ionic serve"