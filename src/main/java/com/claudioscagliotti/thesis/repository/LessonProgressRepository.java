package com.claudioscagliotti.thesis.repository;

import com.claudioscagliotti.thesis.model.LessonEntity;
import com.claudioscagliotti.thesis.model.LessonProgressEntity;
import com.claudioscagliotti.thesis.model.UserEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface LessonProgressRepository extends JpaRepository<LessonProgressEntity, Long> {
    Optional<LessonProgressEntity> findByUserEntityAndLessonEntity(UserEntity user, LessonEntity lesson);

    @Query("SELECT lp FROM LessonProgressEntity lp WHERE lp.lessonEntity.courseEntity.id = :courseId AND lp.userEntity.id = :userId AND lp.status <> com.claudioscagliotti.thesis.enumeration.LessonStatusEnum.COMPLETED ORDER BY lp.lessonEntity.progressiveId ASC")
    Optional<LessonProgressEntity> getNextUncompletedLessonProgressByCourseId(@Param("courseId") Long courseId, @Param("userId") Long userId);

    @Query("SELECT lp FROM LessonProgressEntity lp WHERE lp.lessonEntity.courseEntity.id = :courseId AND lp.userEntity.id = :userId")
    List<LessonProgressEntity> findLessonProgressByCourseIdAndUserId(@Param("courseId") Long courseId, @Param("userId") Long userId);

    @Query("SELECT lp FROM LessonProgressEntity lp WHERE lp.userEntity.id = :userId AND lp.lessonEntity.id = :lessonId")
    Optional<LessonProgressEntity> getLessonProgressByUserIdAndLessonId(@Param("userId") Long userId, @Param("lessonId") Long lessonId);
}
