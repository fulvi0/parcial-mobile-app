import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonicModule, ModalController, AlertController, ActionSheetController, ToastController } from '@ionic/angular';
import { TodoService } from '../services/todo.service';
import { TodoList } from '../models/todo.model';
import { CreateListModalComponent } from '../components/create-list-modal/create-list-modal.component';
import { TaskDetailModalComponent } from '../components/task-detail-modal/task-detail-modal.component';

@Component({
  selector: 'app-home',
  templateUrl: 'home.page.html',
  styleUrls: ['home.page.scss'],
  standalone: true,
  imports: [CommonModule, FormsModule, IonicModule]
})
export class HomePage implements OnInit {
  todoLists: TodoList[] = [];
  searchTerm: string = '';
  filteredLists: TodoList[] = [];

  constructor(
    private todoService: TodoService,
    private modalCtrl: ModalController,
    private alertCtrl: AlertController,
    private actionSheetCtrl: ActionSheetController,
    private toastCtrl: ToastController
  ) {}

  ngOnInit() {
    this.todoService.todoLists$.subscribe(lists => {
      this.todoLists = lists;
      this.filterLists();
    });
  }

  filterLists() {
    if (!this.searchTerm.trim()) {
      this.filteredLists = this.todoLists;
    } else {
      this.filteredLists = this.todoLists.filter(list =>
        list.title.toLowerCase().includes(this.searchTerm.toLowerCase()) ||
        list.description?.toLowerCase().includes(this.searchTerm.toLowerCase())
      );
    }
  }

  async openCreateListModal() {
    const modal = await this.modalCtrl.create({
      component: CreateListModalComponent,
      presentingElement: await this.modalCtrl.getTop()
    });

    await modal.present();

    const { data } = await modal.onWillDismiss();
    if (data?.created) {
      // The list was successfully created, TodoService will update automatically via Observable
      console.log('Lista creada exitosamente');
    }
  }

  async openTaskDetailModal(listId: string) {
    const modal = await this.modalCtrl.create({
      component: TaskDetailModalComponent,
      componentProps: { listId },
      presentingElement: await this.modalCtrl.getTop()
    });

    await modal.present();
  }

  async presentListOptions(list: TodoList) {
    const actionSheet = await this.actionSheetCtrl.create({
      header: list.title,
      buttons: [
        {
          text: 'Compartir Lista',
          icon: 'share-outline',
          handler: () => this.shareList(list.id)
        },
        {
          text: list.isCompleted ? 'Marcar como Pendiente' : 'Completar Lista',
          icon: list.isCompleted ? 'radio-button-off-outline' : 'checkmark-circle-outline',
          handler: () => this.toggleListCompletion(list.id)
        },
        {
          text: 'Eliminar Lista',
          icon: 'trash-outline',
          role: 'destructive',
          handler: () => this.confirmDeleteList(list.id)
        },
        {
          text: 'Cancelar',
          icon: 'close',
          role: 'cancel'
        }
      ]
    });

    await actionSheet.present();
  }

  async shareList(listId: string) {
    const shareText = this.todoService.shareTodoList(listId);

    if (navigator.share) {
      try {
        await navigator.share({
          title: 'Mi Lista de Tareas',
          text: shareText
        });
      } catch (error) {
        this.fallbackShare(shareText);
      }
    } else {
      this.fallbackShare(shareText);
    }
  }

  async fallbackShare(text: string) {
    if (navigator.clipboard) {
      await navigator.clipboard.writeText(text);
      const toast = await this.toastCtrl.create({
        message: 'Lista copiada al portapapeles',
        duration: 2000,
        color: 'success',
        position: 'bottom'
      });
      await toast.present();
    }
  }

  toggleListCompletion(listId: string) {
    const list = this.todoLists.find(l => l.id === listId);
    if (list) {
      this.todoService.updateTodoList(listId, {
        isCompleted: !list.isCompleted,
        completedAt: !list.isCompleted ? new Date() : undefined
      });
    }
  }

  async confirmDeleteList(listId: string) {
    const list = this.todoLists.find(l => l.id === listId);
    if (!list) return;

    const alert = await this.alertCtrl.create({
      header: 'Confirmar Eliminación',
      message: `¿Estás seguro de que deseas eliminar "${list.title}"? Esta acción no se puede deshacer.`,
      buttons: [
        {
          text: 'Cancelar',
          role: 'cancel'
        },
        {
          text: 'Eliminar',
          role: 'destructive',
          handler: () => {
            this.todoService.deleteTodoList(listId);
          }
        }
      ]
    });

    await alert.present();
  }

  getTasksProgress(list: TodoList): { completed: number; total: number; percentage: number } {
    const total = list.tasks.length;
    const completed = list.tasks.filter(task => task.isCompleted).length;
    const percentage = total > 0 ? (completed / total) * 100 : 0;

    return { completed, total, percentage };
  }

  getPriorityTasksCount(list: TodoList): { high: number; medium: number; low: number } {
    const pendingTasks = list.tasks.filter(task => !task.isCompleted);
    return {
      high: pendingTasks.filter(task => task.priority === 'high').length,
      medium: pendingTasks.filter(task => task.priority === 'medium').length,
      low: pendingTasks.filter(task => task.priority === 'low').length
    };
  }

  // Métodos para corregir errores de template
  getCompletedCount(): number {
    return this.todoLists.filter(l => l.isCompleted).length;
  }

  getPendingCount(): number {
    return this.todoLists.filter(l => !l.isCompleted).length;
  }

  trackByListId(index: number, list: TodoList): string {
    return list.id;
  }
}
