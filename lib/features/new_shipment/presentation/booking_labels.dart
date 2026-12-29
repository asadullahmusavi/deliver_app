/// Keep status text consistent between the initial receipt and later visits.
String bookingStatusLabel(String? status) => switch (status) {
      'pending_review' => 'booking_review',
      'approved' => 'booking_approved',
      'rejected' => 'booking_rejected',
      'cancelled' => 'booking_cancelled',
      _ => 'booking_unknown',
    };

String cashStatusLabel(String? status) => switch (status) {
      'pending' => 'booking_cash_pending',
      'awaiting_collection' => 'checkout_awaiting',
      'credit_paid' => 'credit_paid',
      'void' => 'booking_void',
      'paid' || 'collected' => 'booking_paid',
      _ => 'booking_unknown',
    };
