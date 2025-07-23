import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonicModule, ModalController, ToastController } from '@ionic/angular';
import { TodoService } from '../../services/todo.service';

@Component({
  selector: 'app-create-list-modal',
  templateUrl: './create-list-modal.component.html',
  styleUrls: ['./create-list-modal.component.scss'],
  standalone: true,
  imports: [CommonModule, FormsModule, IonicModule]
})
export class CreateListModalComponent implements OnInit {
  listData = {
    title: '',
    description: '',
    color: 'primary',
    icon: 'list-outline'
  };

  get isFormValid(): boolean {
    return this.listData.title.trim().length > 0;
  }

  colors = [
    { name: 'primary', label: 'Azul', value: 'primary' },
    { name: 'secondary', label: 'Morado', value: 'secondary' },
    { name: 'tertiary', label: 'Rosa', value: 'tertiary' },
    { name: 'success', label: 'Verde', value: 'success' },
    { name: 'warning', label: 'Naranja', value: 'warning' },
    { name: 'danger', label: 'Rojo', value: 'danger' }
  ];

  icons = [
    'list-outline', 'briefcase-outline', 'home-outline', 'heart-outline',
    'star-outline', 'rocket-outline', 'book-outline', 'fitness-outline',
    'car-outline', 'camera-outline', 'musical-notes-outline', 'gift-outline'
  ];

  constructor(
    private modalCtrl: ModalController,
    private todoService: TodoService,
    private toastCtrl: ToastController
  ) {}

  ngOnInit() {}

  dismiss() {
    this.modalCtrl.dismiss();
  }

  async createList() {
    if (!this.listData.title.trim()) {
      const toast = await this.toastCtrl.create({
        message: 'Por favor ingresa un título para la lista',
        duration: 2000,
        color: 'warning',
        position: 'top'
      });
      await toast.present();
      return;
    }

    try {
      this.todoService.createTodoList({
        title: this.listData.title.trim(),
        description: this.listData.description?.trim() || '',
        color: this.listData.color,
        icon: this.listData.icon,
        isCompleted: false
      });

      const toast = await this.toastCtrl.create({
        message: '¡Lista creada exitosamente!',
        duration: 2000,
        color: 'success',
        position: 'top'
      });
      await toast.present();

      this.modalCtrl.dismiss({ created: true });
    } catch (error) {
      console.error('Error creating list:', error);
      const toast = await this.toastCtrl.create({
        message: 'Error al crear la lista. Inténtalo de nuevo.',
        duration: 3000,
        color: 'danger',
        position: 'top'
      });
      await toast.present();
    }
  }
}
