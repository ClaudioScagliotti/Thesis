package com.claudioscagliotti.thesis.repository;

import com.claudioscagliotti.thesis.model.LessonCardEntity;
import com.claudioscagliotti.thesis.model.LessonEntity;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface LessonCardRepository extends JpaRepository<LessonCardEntity, Long> {
    List<LessonCardEntity> findByLessonOrderByOrderIndexAsc(LessonEntity lesson);
    long countByLesson(LessonEntity lesson);
}
