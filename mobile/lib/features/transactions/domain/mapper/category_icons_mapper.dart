import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';

class CategoryIcons {
  static final Map<String, IconData> _keywords = {
    // Alimentação
    'alimentacao': Icons.restaurant_rounded,
    'restaurante': Icons.restaurant_rounded,
    'lanche': Icons.restaurant_rounded,
    'pizza': Icons.restaurant_rounded,
    'hamburguer': Icons.restaurant_rounded,
    'ifood': Icons.restaurant_rounded,
    'food': Icons.restaurant_rounded,

    // Mercado
    'mercado': Icons.shopping_cart_rounded,
    'supermercado': Icons.shopping_cart_rounded,
    'atacadao': Icons.shopping_cart_rounded,
    'carrefour': Icons.shopping_cart_rounded,
    'extra': Icons.shopping_cart_rounded,
    'assai': Icons.shopping_cart_rounded,

    // Transporte
    'transporte': Icons.directions_car_rounded,
    'uber': Icons.local_taxi_rounded,
    '99': Icons.local_taxi_rounded,
    'taxi': Icons.local_taxi_rounded,
    'onibus': Icons.directions_bus_rounded,
    'metro': Icons.train_rounded,
    'combustivel': Icons.local_gas_station_rounded,
    'gasolina': Icons.local_gas_station_rounded,
    'alcool': Icons.local_gas_station_rounded,
    'etanol': Icons.local_gas_station_rounded,
    'diesel': Icons.local_gas_station_rounded,
    'posto': Icons.local_gas_station_rounded,

    // Moradia
    'moradia': Icons.home_rounded,
    'casa': Icons.home_rounded,
    'aluguel': Icons.home_rounded,
    'condominio': Icons.apartment_rounded,
    'apartamento': Icons.apartment_rounded,

    // Contas
    'conta': Icons.receipt_long_rounded,
    'agua': Icons.water_drop_rounded,
    'energia': Icons.electric_bolt_rounded,
    'luz': Icons.electric_bolt_rounded,
    'internet': Icons.wifi_rounded,
    'telefone': Icons.phone_android_rounded,
    'fatura': Icons.receipt_long_rounded,
    'boleto': Icons.receipt_long_rounded,

    // Cartão
    'cartao': Icons.credit_card_rounded,
    'credito': Icons.credit_card_rounded,
    'debito': Icons.credit_card_rounded,
    'nubank': Icons.credit_card_rounded,
    'inter': Icons.credit_card_rounded,
    'c6': Icons.credit_card_rounded,

    // Saúde
    'saude': Icons.favorite_rounded,
    'medico': Icons.local_hospital_rounded,
    'hospital': Icons.local_hospital_rounded,
    'farmacia': Icons.medication_rounded,
    'remedio': Icons.medication_rounded,
    'dentista': Icons.medical_services_rounded,
    'academia': Icons.fitness_center_rounded,
    'fitness': Icons.fitness_center_rounded,
    'musculacao': Icons.fitness_center_rounded,

    // Educação
    'educacao': Icons.school_rounded,
    'faculdade': Icons.school_rounded,
    'universidade': Icons.school_rounded,
    'curso': Icons.menu_book_rounded,
    'livro': Icons.menu_book_rounded,
    'mensalidade': Icons.school_rounded,
    'bolsa': Icons.school_rounded,

    // Trabalho e renda
    'salario': Icons.payments_rounded,
    'pagamento': Icons.payments_rounded,
    'holerite': Icons.payments_rounded,
    'freelance': Icons.work_rounded,
    'freela': Icons.work_rounded,
    'trabalho': Icons.work_rounded,
    'comissao': Icons.work_rounded,

    // Investimentos
    'investimento': Icons.trending_up_rounded,
    'acao': Icons.trending_up_rounded,
    'acoes': Icons.trending_up_rounded,
    'fii': Icons.trending_up_rounded,
    'tesouro': Icons.trending_up_rounded,
    'rendimento': Icons.trending_up_rounded,
    'dividendo': Icons.trending_up_rounded,

    // Transferências
    'transferencia': Icons.swap_horiz_rounded,
    'pix': Icons.pix_rounded,
    'ted': Icons.swap_horiz_rounded,
    'doc': Icons.swap_horiz_rounded,

    // Lazer
    'lazer': Icons.sports_esports_rounded,
    'cinema': Icons.movie_rounded,
    'netflix': Icons.movie_rounded,
    'spotify': Icons.music_note_rounded,
    'show': Icons.music_note_rounded,
    'jogo': Icons.sports_esports_rounded,
    'steam': Icons.sports_esports_rounded,

    // Viagem
    'viagem': Icons.flight_rounded,
    'hotel': Icons.hotel_rounded,
    'passagem': Icons.flight_rounded,
    'aereo': Icons.flight_rounded,

    // Compras
    'roupa': Icons.checkroom_rounded,
    'vestuario': Icons.checkroom_rounded,
    'sapato': Icons.checkroom_rounded,
    'tenis': Icons.checkroom_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'amazon': Icons.shopping_bag_rounded,

    // Presentes
    'presente': Icons.card_giftcard_rounded,
    'aniversario': Icons.cake_rounded,
    'natal': Icons.card_giftcard_rounded,

    // Pets
    'pet': Icons.pets_rounded,
    'cachorro': Icons.pets_rounded,
    'gato': Icons.pets_rounded,
    'veterinario': Icons.pets_rounded,
  };

  static IconData fromName(String categoryName) {
    final normalized = removeDiacritics(categoryName).toLowerCase();
    for (final entry in _keywords.entries) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }
    return Icons.category_rounded;
  }
}
