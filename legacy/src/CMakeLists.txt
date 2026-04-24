include_directories(${CMAKE_BINARY_DIR} ${CMAKE_CURRENT_SOURCE_DIR})

set(LIBMECAB_SOURCES
    viterbi.cpp tagger.cpp utils.cpp eval.cpp iconv_utils.cpp
    dictionary_rewriter.cpp dictionary_generator.cpp
    dictionary_compiler.cpp context_id.cpp
    connector.cpp nbest_generator.cpp
    writer.cpp string_buffer.cpp
    tokenizer.cpp param.cpp
    char_property.cpp dictionary.cpp
    feature_index.cpp lbfgs.cpp
    learner_tagger.cpp learner.cpp
    libmecab.cpp
)

add_library(mecab SHARED ${LIBMECAB_SOURCES})
set_target_properties(mecab PROPERTIES OUTPUT_NAME mecab)

target_compile_definitions(mecab PRIVATE 
    -DHAVE_CONFIG_H
    -DDIC_VERSION=${DIC_VERSION}
    -DMECAB_DEFAULT_RC="${MECAB_DEFAULT_RC}"
    -DVERSION="${VERSION}"
    -DPACKAGE="${PACKAGE}"
)

if(HAVE_LIBPTHREAD)
    target_link_libraries(mecab PRIVATE pthread)
endif()

if(Iconv_FOUND)
    target_link_libraries(mecab PRIVATE Iconv::Iconv)
endif()

# Executables
add_executable(mecab_bin mecab.cpp)
set_target_properties(mecab_bin PROPERTIES OUTPUT_NAME mecab)
target_compile_definitions(mecab_bin PRIVATE -DHAVE_CONFIG_H)
target_link_libraries(mecab_bin mecab)

add_executable(mecab-dict-index mecab-dict-index.cpp)
target_compile_definitions(mecab-dict-index PRIVATE -DHAVE_CONFIG_H)
target_link_libraries(mecab-dict-index mecab)

add_executable(mecab-dict-gen mecab-dict-gen.cpp)
target_compile_definitions(mecab-dict-gen PRIVATE -DHAVE_CONFIG_H)
target_link_libraries(mecab-dict-gen mecab)

add_executable(mecab-cost-train mecab-cost-train.cpp)
target_compile_definitions(mecab-cost-train PRIVATE -DHAVE_CONFIG_H)
target_link_libraries(mecab-cost-train mecab)

add_executable(mecab-system-eval mecab-system-eval.cpp)
target_compile_definitions(mecab-system-eval PRIVATE -DHAVE_CONFIG_H)
target_link_libraries(mecab-system-eval mecab)

add_executable(mecab-test-gen mecab-test-gen.cpp)
target_compile_definitions(mecab-test-gen PRIVATE -DHAVE_CONFIG_H)
target_link_libraries(mecab-test-gen mecab)

# Installation
install(TARGETS mecab mecab_bin mecab-dict-index mecab-dict-gen mecab-cost-train mecab-system-eval mecab-test-gen
    RUNTIME DESTINATION bin
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
)

install(FILES mecab.h DESTINATION include)
