package com.claudioscagliotti.thesis.service.impl;

import com.claudioscagliotti.thesis.dto.response.LessonProgressDto;
import com.claudioscagliotti.thesis.enumeration.LessonStatusEnum;
import com.claudioscagliotti.thesis.enumeration.QuizResultEnum;
import com.claudioscagliotti.thesis.model.LessonEntity;
import com.claudioscagliotti.thesis.model.LessonProgressEntity;
import com.claudioscagliotti.thesis.model.UserEntity;
import com.claudioscagliotti.thesis.repository.LessonCardRepository;
import com.claudioscagliotti.thesis.repository.LessonProgressRepository;
import com.claudioscagliotti.thesis.repository.LessonRepository;
import com.claudioscagliotti.thesis.service.LessonProgressService;
import com.claudioscagliotti.thesis.service.UserService;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class LessonProgressServiceImpl implements LessonProgressService {

    private final LessonRepository lessonRepository;
    private final LessonProgressRepository lessonProgressRepository;
    private final LessonCardRepository lessonCardRepository;
    private final UserService userService;

    public LessonProgressServiceImpl(LessonRepository lessonRepository,
                                     LessonProgressRepository lessonProgressRepository,
                                     LessonCardRepository lessonCardRepository,
                                     UserService userService) {
        this.lessonRepository = lessonRepository;
        this.lessonProgressRepository = lessonProgressRepository;
        this.lessonCardRepository = lessonCardRepository;
        this.userService = userService;
    }

    @Override
    @Transactional(readOnly = true)
    public LessonProgressDto getLessonProgress(String username, Long lessonId) {
        UserEntity user = userService.findByUsername(username);
        LessonEntity lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new EntityNotFoundException("Lesson not found with id: " + lessonId));

        LessonProgressEntity progress = lessonProgressRepository
                .findByUserEntityAndLessonEntity(user, lesson)
                .orElseThrow(() -> new EntityNotFoundException("Lesson progress not found for user: " + username + " and lesson: " + lessonId));

        return toDto(progress);
    }

    @Override
    @Transactional
    public LessonProgressDto updateLessonProgress(String username, Long lessonId, Integer newCompletedCards) {
        if (newCompletedCards == null || newCompletedCards < 0) {
            throw new IllegalArgumentException("newCompletedCards must be >= 0");
        }

        UserEntity user = userService.findByUsername(username);
        LessonEntity lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new EntityNotFoundException("Lesson not found with id: " + lessonId));

        LessonProgressEntity progress = lessonProgressRepository
                .findByUserEntityAndLessonEntity(user, lesson)
                .orElseGet(() -> new LessonProgressEntity(lesson, user, 0f, 0, null, LessonStatusEnum.UNCOMPLETED));

        int totalCards = lesson.getTotalCards() != null ? lesson.getTotalCards() : (int) lessonCardRepository.countByLesson(lesson);
        int updatedCompleted = progress.getCompletedCards() == null ? 0 : progress.getCompletedCards();

        // Guard to avoid exceeding total
        updatedCompleted = Math.min(updatedCompleted + newCompletedCards, totalCards);

        progress.setCompletedCards(updatedCompleted);
        progress.setProgress(totalCards == 0 ? 0f : (updatedCompleted * 1.0f / totalCards) * 100.0f);

        // Update status if all cards done and quiz is not failed
        if (updatedCompleted == totalCards) {
            if (progress.getQuizResult() == QuizResultEnum.SUCCEEDED || progress.getQuizResult() == null) {
                progress.setStatus(LessonStatusEnum.COMPLETED);
            }
        } else if (progress.getStatus() == null || progress.getStatus() == LessonStatusEnum.COMPLETED) {
            progress.setStatus(LessonStatusEnum.UNCOMPLETED);
        }

        LessonProgressEntity saved = lessonProgressRepository.save(progress);
        return toDto(saved);
    }

    @Override
    @Transactional
    public void completeLesson(UserEntity userEntity, LessonEntity lessonEntity, LessonProgressEntity lessonProgressEntity) {
        int totalCards = lessonEntity.getTotalCards() != null ? lessonEntity.getTotalCards() : (int) lessonCardRepository.countByLesson(lessonEntity);
        lessonProgressEntity.setCompletedCards(totalCards);
        lessonProgressEntity.setProgress(totalCards == 0 ? 0f : 100.0f);
        if (lessonProgressEntity.getQuizResult() == QuizResultEnum.SUCCEEDED) {
            lessonProgressEntity.setStatus(LessonStatusEnum.COMPLETED);
        } else if (lessonProgressEntity.getQuizResult() == QuizResultEnum.FAILED) {
            lessonProgressEntity.setStatus(LessonStatusEnum.QUIZ_FAILED);
        } else {
            lessonProgressEntity.setStatus(LessonStatusEnum.UNCOMPLETED);
        }
        lessonProgressRepository.save(lessonProgressEntity);
    }

    @Override
    @Transactional
    public void createLessonProgress(UserEntity userEntity, Long lessonId, Integer newCompletedCard) {
        LessonEntity lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new EntityNotFoundException("Lesson not found with id: " + lessonId));

        lessonProgressRepository.findByUserEntityAndLessonEntity(userEntity, lesson).ifPresent(lp -> {
            throw new IllegalStateException("Progress already exists for user and lesson");
        });

        int totalCards = lesson.getTotalCards() != null ? lesson.getTotalCards() : (int) lessonCardRepository.countByLesson(lesson);
        int completed = Math.min(newCompletedCard == null ? 0 : newCompletedCard, totalCards);
        float progress = totalCards == 0 ? 0f : (completed * 1.0f / totalCards) * 100.0f;

        LessonProgressEntity toCreate = new LessonProgressEntity(lesson, userEntity, progress, completed, null, LessonStatusEnum.UNCOMPLETED);
        lessonProgressRepository.save(toCreate);
    }

    private LessonProgressDto toDto(LessonProgressEntity entity) {
        LessonProgressDto dto = new LessonProgressDto();
        dto.setId(entity.getId());
        dto.setLessonId(entity.getLessonEntity() != null ? entity.getLessonEntity().getId() : null);
        dto.setUsername(entity.getUserEntity() != null ? entity.getUserEntity().getUsername() : null);
        dto.setProgress(entity.getProgress());
        dto.setCompletedCards(entity.getCompletedCards());
        dto.setQuizResult(entity.getQuizResult());
        dto.setStatus(entity.getStatus());
        return dto;
    }
}
