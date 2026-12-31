import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/content_report.dart';
import '../models/participation.dart';
import '../models/request_comment.dart';
import '../models/service_category.dart';
import '../models/service_request.dart';
import '../models/status_history_entry.dart';
import 'password_hasher.dart';

/// Complete offline dataset bundle seeded on first Servixa launch.
class ServixaSeedBundle {
  const ServixaSeedBundle({
    required this.users,
    required this.passwordHashesByUserId,
    required this.requests,
    required this.participations,
    required this.comments,
    required this.statusHistory,
    required this.notifications,
    required this.reports,
  });

  final List<AppUser> users;
  final Map<String, String> passwordHashesByUserId;
  final List<ServiceRequest> requests;
  final List<Participation> participations;
  final List<RequestComment> comments;
  final List<StatusHistoryEntry> statusHistory;
  final List<AppNotification> notifications;
  final List<ContentReport> reports;
}

abstract final class SeedDataService {
  /// Default demo password hashed with salted SHA-256 for seeded accounts.
  static const String demoPassword = 'Password@123';

  static ServixaSeedBundle createInitialBundle({DateTime? now}) {
    final base = now ?? DateTime(2026, 12, 31, 10, 0);

    final users = <AppUser>[
      AppUser(
        id: 'u_maya',
        name: 'Maya Rao',
        email: 'maya@servixa.local',
        role: UserRole.member,
        phone: '+91 98450 11223',
        location: 'Block A, Indiranagar',
        bio: 'Apartment resident coordinating local home repairs.',
        joinedAt: base.subtract(const Duration(days: 90)),
        completedJobs: 4,
        rating: 4.8,
        isVerified: true,
      ),
      AppUser(
        id: 'u_arjun',
        name: 'Arjun Nair',
        email: 'arjun@servixa.local',
        role: UserRole.provider,
        phone: '+91 98450 44556',
        location: 'Koramangala',
        bio: 'Licensed electrician and appliance repair specialist.',
        joinedAt: base.subtract(const Duration(days: 120)),
        completedJobs: 19,
        rating: 4.9,
        isVerified: true,
      ),
      AppUser(
        id: 'u_priya',
        name: 'Priya Menon',
        email: 'priya@servixa.local',
        role: UserRole.volunteer,
        phone: '+91 98450 77889',
        location: 'HSR Layout',
        bio: 'Community volunteer supporting seniors and garden drives.',
        joinedAt: base.subtract(const Duration(days: 60)),
        completedJobs: 9,
        rating: 5.0,
        isVerified: true,
      ),
      AppUser(
        id: 'u_admin',
        name: 'Rohan Kulkarni',
        email: 'mod@servixa.local',
        role: UserRole.moderator,
        phone: '+91 98450 99001',
        location: 'Servixa Ops Desk',
        bio: 'Community moderator reviewing reports and lifecycle locks.',
        joinedAt: base.subtract(const Duration(days: 180)),
        completedJobs: 12,
        rating: 4.9,
        isVerified: true,
      ),
    ];

    final passwordHashes = <String, String>{
      for (final user in users) user.id: PasswordHasher.hash(demoPassword),
    };

    final requests = <ServiceRequest>[
      ServiceRequest(
        id: 'req_101',
        title: 'Kitchen sink slow leak repair',
        description: 'Under-sink P-trap drips continuously when the faucet runs.',
        category: ServiceCategory.plumbing,
        status: RequestStatus.open,
        priority: RequestPriority.high,
        createdByUserId: 'u_maya',
        location: 'Block A, Flat 302',
        scheduledFor: base.add(const Duration(days: 1, hours: 2)),
        estimatedBudget: 45,
        maxParticipants: 2,
        tags: const ['plumbing', 'kitchen'],
        createdAt: base.subtract(const Duration(hours: 18)),
        updatedAt: base.subtract(const Duration(hours: 18)),
      ),
      ServiceRequest(
        id: 'req_102',
        title: 'Hallway ceiling fan capacitor fix',
        description: 'Fan spins slowly on speed 5; likely needs a capacitor swap.',
        category: ServiceCategory.electrical,
        status: RequestStatus.inProgress,
        priority: RequestPriority.medium,
        createdByUserId: 'u_maya',
        assignedToUserId: 'u_arjun',
        location: 'Block A, Flat 302',
        scheduledFor: base.add(const Duration(hours: 3)),
        estimatedBudget: 30,
        maxParticipants: 1,
        tags: const ['electrical', 'fan'],
        createdAt: base.subtract(const Duration(days: 2)),
        updatedAt: base.subtract(const Duration(hours: 4)),
      ),
      ServiceRequest(
        id: 'req_103',
        title: 'Weekend park cleanup drive',
        description: 'Gathering volunteers for leaf clearing and bench wiping at the courtyard.',
        category: ServiceCategory.communityHelp,
        status: RequestStatus.open,
        priority: RequestPriority.low,
        createdByUserId: 'u_priya',
        location: 'Central Park Gate 2',
        scheduledFor: base.add(const Duration(days: 3)),
        estimatedBudget: 0,
        maxParticipants: 10,
        tags: const ['volunteer', 'courtyard'],
        createdAt: base.subtract(const Duration(days: 1)),
        updatedAt: base.subtract(const Duration(days: 1)),
      ),
      ServiceRequest(
        id: 'req_104',
        title: 'Home Wi-Fi router mesh setup',
        description: 'Need help extending dual-band Wi-Fi coverage to two upstairs bedrooms.',
        category: ServiceCategory.itSupport,
        status: RequestStatus.resolved,
        priority: RequestPriority.medium,
        createdByUserId: 'u_maya',
        assignedToUserId: 'u_arjun',
        location: 'Block C, Flat 105',
        estimatedBudget: 40,
        maxParticipants: 1,
        tags: const ['wifi', 'router'],
        createdAt: base.subtract(const Duration(days: 7)),
        updatedAt: base.subtract(const Duration(days: 5)),
      ),
    ];

    final participations = <Participation>[
      Participation(
        id: 'part_1',
        requestId: 'req_102',
        userId: 'u_arjun',
        userName: 'Arjun Nair',
        status: ParticipationStatus.accepted,
        joinedAt: base.subtract(const Duration(days: 1, hours: 10)),
        note: 'Bringing a 2.5 µF spare capacitor and tester.',
      ),
      Participation(
        id: 'part_2',
        requestId: 'req_103',
        userId: 'u_maya',
        userName: 'Maya Rao',
        status: ParticipationStatus.applied,
        joinedAt: base.subtract(const Duration(hours: 6)),
        note: 'Can bring gloves and garbage bags.',
      ),
    ];

    final comments = <RequestComment>[
      RequestComment(
        id: 'cmt_1',
        requestId: 'req_102',
        authorId: 'u_arjun',
        authorName: 'Arjun Nair',
        message: 'On my way after 1 PM. Please keep the main breaker accessible.',
        createdAt: base.subtract(const Duration(hours: 3)),
      ),
      RequestComment(
        id: 'cmt_2',
        requestId: 'req_102',
        authorId: 'u_maya',
        authorName: 'Maya Rao',
        message: 'Confirmed! Security at Gate 1 will let you in.',
        createdAt: base.subtract(const Duration(hours: 2)),
      ),
    ];

    final statusHistory = <StatusHistoryEntry>[
      StatusHistoryEntry(
        id: 'hist_1',
        requestId: 'req_102',
        fromStatus: null,
        toStatus: RequestStatus.open,
        changedByUserId: 'u_maya',
        changedByName: 'Maya Rao',
        changedAt: base.subtract(const Duration(days: 2)),
        note: 'Request created',
      ),
      StatusHistoryEntry(
        id: 'hist_2',
        requestId: 'req_102',
        fromStatus: RequestStatus.open,
        toStatus: RequestStatus.inProgress,
        changedByUserId: 'u_arjun',
        changedByName: 'Arjun Nair',
        changedAt: base.subtract(const Duration(hours: 4)),
        note: 'Started ceiling fan inspection',
      ),
      StatusHistoryEntry(
        id: 'hist_3',
        requestId: 'req_104',
        fromStatus: RequestStatus.inProgress,
        toStatus: RequestStatus.resolved,
        changedByUserId: 'u_maya',
        changedByName: 'Maya Rao',
        changedAt: base.subtract(const Duration(days: 5)),
        note: 'Signal verified in both rooms',
      ),
    ];

    final notifications = <AppNotification>[
      AppNotification(
        id: 'not_1',
        title: 'Status updated to In Progress',
        body: 'Arjun Nair started "Hallway ceiling fan capacitor fix".',
        type: NotificationType.statusUpdate,
        relatedRequestId: 'req_102',
        createdAt: base.subtract(const Duration(hours: 4)),
      ),
      AppNotification(
        id: 'not_2',
        title: 'New comment on your request',
        body: 'Arjun Nair: On my way after 1 PM.',
        type: NotificationType.newComment,
        relatedRequestId: 'req_102',
        createdAt: base.subtract(const Duration(hours: 3)),
      ),
      AppNotification(
        id: 'not_3',
        title: 'Welcome to Servixa',
        body: 'All seeded data runs offline locally on this device.',
        type: NotificationType.system,
        createdAt: base.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];

    final reports = <ContentReport>[
      ContentReport(
        id: 'rep_1',
        targetId: 'req_101',
        targetType: 'request',
        reporterUserId: 'u_priya',
        reason: ReportReason.misleading,
        status: ReportStatus.underReview,
        createdAt: base.subtract(const Duration(hours: 5)),
        details: 'Sample report item for moderator queue testing.',
      ),
    ];

    return ServixaSeedBundle(
      users: users,
      passwordHashesByUserId: passwordHashes,
      requests: requests,
      participations: participations,
      comments: comments,
      statusHistory: statusHistory,
      notifications: notifications,
      reports: reports,
    );
  }
}
