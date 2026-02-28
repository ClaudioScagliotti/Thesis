package com.claudioscagliotti.thesis.model;

import com.claudioscagliotti.thesis.enumeration.LessonCardTypeEnum;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

@Getter
@Setter
@ToString(exclude = "lesson")
@NoArgsConstructor
@Entity
@Table(name = "lesson_card", uniqueConstraints = {
        @UniqueConstraint(name = "uk_lesson_order", columnNames = {"lesson_id", "order_index"})
})
public class LessonCardEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false, fetch = FetchType.LAZY)
    @JoinColumn(name = "lesson_id", nullable = false)
    private LessonEntity lesson;

    @Column(name = "order_index", nullable = false)
    private Integer orderIndex;

    @Enumerated(EnumType.STRING)
    @Column(name = "type", length = 30, nullable = false)
    private LessonCardTypeEnum type;

    @Column(name = "content")
    private String content; // for TEXT/MARKDOWN/CODE

    @Column(name = "media_url")
    private String mediaUrl; // for IMAGE/VIDEO

    @PrePersist
    @PreUpdate
    private void validate() {
        if (type == LessonCardTypeEnum.TEXT || type == LessonCardTypeEnum.MARKDOWN || type == LessonCardTypeEnum.CODE) {
            if (content == null || content.isBlank()) {
                throw new IllegalArgumentException("Content must be provided for TEXT/MARKDOWN/CODE card types");
            }
        }
        if (type == LessonCardTypeEnum.IMAGE || type == LessonCardTypeEnum.VIDEO) {
            if (mediaUrl == null || mediaUrl.isBlank()) {
                throw new IllegalArgumentException("mediaUrl must be provided for IMAGE/VIDEO card types");
            }
        }
    }
}
